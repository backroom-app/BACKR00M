# open4a anim-p5: Ghidra read of Now Playing queue/lyrics animators

Source: `/home/user/ghidra-out/batches/open4a/anim-p5.c` (33 functions, Apple iOS 27 Music.app decompile).
`unaff_x20` = Swift self (NowPlayingViewController unless noted). `_TtC5Music24NowPlayingViewController::x` = field offset symbol. `objc_stub::sel` = ObjC message send, selector not shown in the file, so the selector names given here are inferred from argument shapes. Doubles are decoded from their hex bit patterns. "Trap" means a SoftwareBreakpoint (Swift force-unwrap or bounds failure).

Helpers called but not defined in this file are named by address only (for example FUN_1006c7ad4, FUN_1006b8f0c, FUN_10077dbbc).

---

## FUN_1006b74a0 @ 0x1006b74a0

- **Does:** Dismisses the queue or lyrics panel. The log strings "dismissQueue" and "dismissQueue reversing" name it. `param_1` is a 7-word target payload (the new mode state). Bit 0 of `param_2` is the animated flag.
  - Reduce Motion on and animated: cross-dissolves the controls view for 0.3 s, with a closure that does the state change, then returns.
  - Otherwise: calls `beginAppearanceTransition(NO, animated)` on `p[0]`. If `animationData` is already running with a "regular" payload (tag 0 check), it appends a completion, logs "dismissQueue reversing", and calls FUN_10077eab4 to reverse.
  - Otherwise: gets an AnimationData from FUN_1006b8f0c(view, animated). If it returns nil, tears down at once (remove child view and child VC, unhide controls, `endAppearanceTransition`, `layoutIfNeeded`). If it returns an object, writes the new 7 words into it, inserts the child view, appends a completion, stores the object in `self.animationData`, and starts it through FUN_10069fd10.
- **Fields:**
  - `controlsViewController` (nil-checked, trap if nil).
  - `animationData` (offset held in `local_f0`).
  - AnimationData `+0x18` (completion array), `+0x38..+0x68` (the 7-word payload: the old one is read, the new one is written).
  - Payload `p[0]` child VC, `p[1]` child view, `p[3]` the second view argument to FUN_10101f520, `p[2]`, `p[4]`, `p[5]`, `p[6]` state words.
  - Controls `artworkView`.
- **Calls:**
  - ObjC: `_UIAccessibilityIsReduceMotionEnabled`; a UIView-class transition call (FUN_10102f500, inferred `transitionWithView:duration:options:animations:completion:`); `beginAppearanceTransition:animated:`; `endAppearanceTransition`; `removeFromSuperview`; `removeFromParentViewController`; `setHidden:`; `layoutIfNeeded`; `view`; FUN_10101f520 (inferred insert-subview).
  - Swift helpers: FUN_1006c7ad4 (payload read), FUN_1006c3838 (begin layout for old payload), FUN_1006c35bc (end layout for old payload), FUN_1006b8f0c (AnimationData get/create, inferred), FUN_10077eab4 (drive/reverse), FUN_10069fd10 (start, inferred), FUN_1001b4508, FUN_1006a4ae4(1,1), FUN_1006b3d28, FUN_100771464, FUN_10069ca20.
  - Closure wrappers: FUN_1006c7ac8, FUN_10024bdc4, FUN_10024bd98, thunk_FUN_10004d6c4 (appended to completion arrays).
  - Logging: os.Logger via FUN_100005f84 with `_swift_once` (FUN_10077dbbc).
- **Values:**
  - `0x3fd3333333333333` = 0.3 s, cross-dissolve duration (Reduce Motion path).
  - `0x500000` transition option = `5 << 20`, which is CrossDissolve (inferred from the bit pattern).
  - `setHidden:` with 0 (NO).
  - Animated flag = `param_2` bit 0.
  - Tag test on the payload word uses shift 0x3e (bits 62 and 63).
- **Unsure:**
  - Whether the Reduce Motion closure does the same state change as the main path.
  - What FUN_1006b8f0c returns and when it returns nil (inferred: nil when no animation is needed).
  - What FUN_10101f520 inserts and where (inferred: child view inserted below or above a reference view).
  - Whether `p[3]` is a view or a layout value.

---

## FUN_1006b85bc @ 0x1006b85bc

- **Does:** Builds and returns one grouped animator (object of size 0x70) for the Now Playing view `param_1`. It has two tracks:
  - Track A: spring, wrapper `lVar8`.
  - Track B: bezier ease, wrapper `lVar9`.
  - Direction flag: the sign bit of `param_2+0x18`, a 7-word mode payload. Sign set means tag 2 or 3 ("regular", no panel). Sign clear means tag 0 (queue) or tag 1 (lyrics).
  - Appends a completion closure (FUN_1006c5858, captures self) to the group's completion array and returns the group.
- **Track A (spring):**
  - Animator IVar4 = UIViewPropertyAnimator initialised with a UISpringTimingParameters (inferred `initWithDuration:timingParameters:`, duration 0 meaning spring-determined).
  - Spring: mass 1.0, stiffness 450, damping 45, initial velocity (0, 0).
  - Immediate closure FUN_1006c57e4 (applies a captured CGAffineTransform).
  - Animation closure thunk_FUN_1006c5820 (captures view).
  - Forward delay `+0x38` = 0.07 s if sign clear, else 0.
- **Track B (bezier):**
  - Animator IVar3 = UIViewPropertyAnimator, duration 0.3 s if sign set, else 0.18 s, curve cubic-bezier control points (0.42, 0) and (0.58, 1.0), i.e. CSS/UIKit ease-in-out (inferred from the constants).
  - Immediate closure thunk_FUN_1001d10c0 and animation closure thunk_FUN_1005d2734 (both capture view).
  - Forward delay `+0x38` = `DAT_101114a40` table entry (index 0 if sign set, else index 8). Table not in this file.
- **Transform (captured in track A):**
  - If sign set and `self.layoutType` != 3: translate by (0, h), then scale 0.95, where h is the height of `controlsViewController.contentLayoutGuide` (inferred: FUN_101020dc0 gets the guide's frame, `CGRectGetHeight`).
  - Otherwise: scale 0.9 about the origin, no translation.
- **Fields:**
  - `controlsViewController` (nil-checked) and its `contentLayoutGuide`.
  - `self.layoutType` byte, compared with 3.
  - Wrapper layout: `+0x10` animator, `+0x18/+0x20` immediate closure and ctx, `+0x28/+0x30` animation closure and ctx, `+0x38` forward delay, `+0x40` reverse delay (0), `+0x48` done flag (0).
- **Calls:**
  - Animator and timing inits: FUN_10101e180 (inferred `initWithDuration:controlPoint1:controlPoint2:`), FUN_10101e1c0 (inferred `initWithDuration:timingParameters:`), FUN_10101e6a0 (inferred `UISpringTimingParameters initWithMass:stiffness:damping:initialVelocity:`).
  - CGAffineTransform: `MakeTranslation`, `MakeScale`, `Scale`, `CGRectGetHeight`.
  - Class metadata: FUN_10077f4b0 (group, size 0x70), FUN_10077f4d4 (wrapper, size 0x49).
  - Group builder: FUN_100780ca0(A, B).
  - Array append: FUN_10085891c.
- **Values:**
  - Bezier duration 0.3 (`0x3fd3333333333333`) or 0.18 (`0x3fc70a3d70a3d70a`).
  - Control points 0.42 (`0x3fdae147ae147ae1`), 0.58 (`0x3fe28f5c28f5c28f`), 0, 1.0 (`0x3ff0000000000000`).
  - Spring mass 1.0, stiffness 450 (`0x407c200000000000`), damping 45 (`0x4046800000000000`), velocity (0, 0).
  - Spring forward delay 0.07 (`0x3fb1eb851eb851ec`) or 0.
  - Scale 0.95 (`0x3fee666666666666`) and 0.9 (`0x3feccccccccccccd`).
  - Sign-bit threshold `0x7fffffffffffffff`.
  - `layoutType` == 3 is a special case.
- **Unsure:**
  - Which view `param_1` is (inferred: the Now Playing artwork or content).
  - What the two closures change (the property of track B is not named in this file; the log names in FUN_10077eab4 suggest opacity, inferred).
  - Table value `DAT_101114a40`.
  - Whether the group completion FUN_1006c5858 is the "done" hook.
  - Callers: none in this batch (level 0).

---

## FUN_1006b9c90 @ 0x1006b9c90

- **Does:** Refreshes the morphing motion artwork for the controls layout. Returns 0 in every path. Early returns when FUN_100198444(`param_5`) is true, or when there is no `morphingMotionArtworkContainer`.
  - If not `shouldShowMotionBackground` and the container's `state` does not have bit 0x29 set: the size comes from the controls' `artworkView` through `CGSize.scaled` (MediaCoreUI).
  - Otherwise: the size is the container's `bounds`.
  - Then takes a snapshot with FUN_101024f00(container, 0). If controls' `artworkView` exists, calls FUN_100771cc0(snapshot, `param_5 & 1`).
- **Fields:**
  - `controlsViewController`, nil-checked.
  - `morphingMotionArtworkContainer` (self offset).
  - `shouldShowMotionBackground` byte, bit 0.
  - Container `state` (`MorphingMotionArtworkContainer::state`), with byte `+0x29` bit 0 of `MorphingMotionArtworkState`, and its `__observationRegistrar`.
  - Controls `artworkView`.
- **Calls:** FUN_100198444 (predicate), Observation `access(keyPath:)` with `_swift_getKeyPath`, FUN_1006c55bc, FUN_10006c420, `CGSize.scaled`, `bounds`, FUN_101024f00, FUN_100771cc0.
- **Values:** None numeric. Bit 0 tests only. `param_5` bit 0 is the animated flag (inferred).
- **Unsure:** What FUN_100198444 and FUN_100771cc0 test or do. Meaning of the `scaled` arguments `param_3`, `param_4`.

---

## FUN_1006b9ed8 @ 0x1006b9ed8

- **Does:** Refreshes the square motion background for the Now Playing content.
  - Early out when FUN_100198444(`param_5`) is true or `currentMotionData` is nil.
  - If FUN_10025ac18(`param_3`, `param_4`, 0) is false (inferred: the bounds do not match), reads a Combine `@Published` value from `currentMotionData`. If that value is a real case (not the -1 sentinel), calls FUN_100049454 on it (inferred: gets the NowPlayingContentView).
    - If `param_5` != 4, and not (iPad with feature 13 disabled): calls FUN_100772808 and FUN_100772938, then fades `squareMotionSnapshot` in with `UIView.animate` (duration 0.2, delay 0.15, options 0). The animation closure is thunk_FUN_1006c53dc (captures the snapshot). The completion is thunk_FUN_1006c541c.
  - Else if `param_5` != 4: if FUN_1006b5f64 is false, sets the alpha of FUN_10069ca20()'s view to 1.0. Then calls FUN_1006b9c90(0) and returns.
- **Fields:**
  - `controlsViewController` (nil-checked).
  - `currentMotionData` (Combine `@Published`, keypaths via `_swift_getKeyPath`).
  - NowPlayingContentView `squareMotionSnapshot`.
- **Calls:** FUN_100198444, FUN_10025ac18, FUN_100049454, FUN_1000288a0 and `FeatureFlags.isEnabled` (MusicUtilities), FUN_100772808, FUN_100772938, FUN_1006b5f64, FUN_10069ca20, FUN_1006b9c90. ObjC: `traitCollection`, `userInterfaceIdiom`, `bounds`, `setAlpha:`, `view`, and FUN_1010175c0 (inferred `animateWithDuration:delay:options:animations:completion:` on the UIView class).
- **Values:**
  - Duration `0x3fc999999999999a` = 0.2 s.
  - Delay `0x3fc3333333333333` = 0.15 s.
  - Options 0 (inferred: default ease-in-out).
  - Alpha 1.0 (`0x3ff0000000000000`).
  - `userInterfaceIdiom` == 1 (iPad).
  - Feature case 13 (`0xd`) stored in `local_90` before the feature check (inferred).
  - `param_5` == 4 suppresses the animation.
- **Unsure:**
  - Meaning of `param_5` (probably an update-reason enum, inferred).
  - FUN_10025ac18 and FUN_1006b5f64 predicates.
  - Whether feature 13 is the right case (the stored value and the isEnabled call do not visibly match).
  - What the snapshot looks like when it fades in.

---

## FUN_1006ba280 @ 0x1006ba280

- **Does:** Closure body (called by the thunk FUN_1006c573c). Context is a weak box at `+0x10` holding NowPlayingViewController. If self is alive and `self.mode` has tag 0 (queue):
  - Sets `controls.contentView` (weak) to the payload's word 2.
  - Runs FUN_1001cf898 before and FUN_1001cf940 after the layout work (inferred install and end helpers).
  - Sets word 1's `translatesAutoresizingMaskIntoConstraints` to NO.
  - Activates the NSLayoutConstraint array in word 5 (bridged) with `activateConstraints:`.
  - Returns 0.
- **Fields:** Weak self at box `+0x10`. `mode` payload (4 words, tag in word 3 bits 62/63). `controls.contentView` (weak).
- **Calls:** `swift_unknownObjectWeakLoadStrong`, `swift_unknownObjectWeakAssign`, `swift_beginAccess`, FUN_1001cf898, FUN_1001b4204, FUN_1001cf940, FUN_100005e48 (NSLayoutConstraint metadata), `_bridgeToObjectiveC`, `setTranslatesAutoresizingMaskIntoConstraints:`, `activateConstraints:`.
- **Values:** Tag 0 gate. NO (0) for autoresizing.
- **Unsure:** Which payload word is which view (words 1 and 2 are inferred). FUN_1001cf898/940 behaviour (inferred install/uninstall, since the pair also wraps FUN_1006b74a0's reversal).

---

## FUN_1006ba3f8 @ 0x1006ba3f8

- **Does:** Completion for `presentQueue` (the log strings name it).
  - If weak self is nil, or `self.animationData` is nil, or it differs from the passed animation object, or `self.mode` tag != 0: logs "presentQueue completion, removing from superview" and removes the view `param_3` from its superview. Returns the `removeFromSuperview` result.
  - Otherwise: logs "presentQueue completion", sets `controls.contentView` (weak) to `param_4`, and calls FUN_1001b4204 on it.
- **Fields:** Weak self (`+0x10`), `animationData`, `mode` tag, `controls.contentView`.
- **Calls:** `swift_beginAccess`, `swift_unknownObjectWeakLoadStrong`/`WeakAssign`, FUN_1001b4204, `removeFromSuperview`, os.Logger (FUN_100005f84, FUN_10077dbbc), `__os_log_impl`, `os_log_type_enabled`.
- **Values:** Tag shift 0x3e. Log buffer size 2.
- **Unsure:** The return value (it is whatever `removeFromSuperview` returns). FUN_1001b4204's effect.

---

## FUN_1006bbfc0 @ 0x1006bbfc0

- **Does:** Builds an analytics `MetricsEvent.Page` (indirect result `param_1`) for the mode on screen, called by FUN_1006bd460.
  - Mode tag 0: identifier "UpNext".
  - Mode tag 2 or 3: identifier "NowPlaying".
  - Mode tag 1 (lyrics): reads the lyrics VC's `state` tag byte at `+8`.
    - 0: "LyricsNone".
    - 1: reads the kind byte at `+0`. 2 gives "LyricsStatic", 1 gives "LyricsSyllable", anything else gives a 16-character literal (not decoded). A Bool recorded in details comes from the playing item's `hasStoreLyrics` and `ApplicationCapabilities.shared`.
    - Any other tag: returns an empty (nil) page.
  - The page type is always "NowPlaying". URL is nil, search term is nil.
- **Fields:** `mode` word 0 (lyrics VC), `mode` word 3 tag, lyrics `state` byte `+8` (tag) and `+0` (kind), `nowPlaying`, `tracklist`, `playingItem`.
- **Calls:** FUN_100005760 (metadata), FUN_1001cf898, FUN_10002aecc, `MetricsEvent.Page` init (the `cfC` symbol), `MetricsEvent.Page` metadata, `ApplicationCapabilities.shared`, `hasStoreLyrics`, `tracklist`, `playingItem`, URL metadata.
- **Values:**
  - Tag shift 0x3e.
  - "UpNext" (6 chars), "NowPlaying" (10 chars), "LyricsNone" (10), "LyricsStatic" (12), "LyricsSyllable" (14).
  - One 16-character literal, not decoded.
  - `local_d0 == 1` for the Bool.
- **Unsure:** The 16-character literal. The `ApplicationCapabilities` flag name. FUN_10002aecc.

---

## FUN_1006bd460 @ 0x1006bd460

- **Does:** Reports a Click metric for a Now Playing control and sends it to `MetricsReportingController.shared` with group-activity state.
  - `param_1` is the control index. With `param_2` == 1 (button mode): 0 is "showLyrics", 1 is "hideLyrics", 2 is "showUpNext", 3 is "hideUpNext". Otherwise the index is printed as an Int string.
  - `param_2`: char flag (1 = button mode).
  - `param_4`: 2-byte value, default 0xff00 (no value).
  - Target: if `playingItem` has a metadata object, takes its innermost model, the MusicKit GenericItem, and its `metricsContentType` as the ActionDetails key. Otherwise empty details.
  - Builds the Page through FUN_1006bbfc0, the Click via `MetricsEvent.Click` init, and sends it with the GroupActivitiesManager state: `hasJoined`, `participantsCount`, `maxParticipantsCount`.
- **Fields:** `playingItem`. The GroupActivitiesManager singleton (global DAT_1014d28d8 after `_swift_once` DAT_101430da0 → FUN_10036e818), field `maxParticipantsCount`.
- **Calls:** FUN_1006bbfc0, FUN_1006c58f4 (sentinel test), FUN_1006c5908 (not in file), FUN_100304bec, FUN_100930f74, FUN_100603df4, FUN_1006c5978 (destroy Click). Swift: `GroupActivitiesManager.shared`, `hasJoined`, `participantsCount`, `MetricsReportingController.shared`, `MetricsEvent.Click` init. ObjC: `UIApplication.sharedApplication`, `metadataObject`, `innermostModelObject`, `tracklist`, `playingItem`.
- **Values:**
  - 0xff00 sentinel.
  - Label-mode target class 5 and identifier 0x1e (30). Int-mode target class 0xe (14) and identifier 0x2d (45). The last two are inferred enums.
- **Unsure:** Meaning of 5, 14, 30, 45. FUN_100304bec and FUN_100930f74 (probably the top-level target view controller). The exact mapping of label indices is inferred from the string decode.

---

## FUN_1006c35bc @ 0x1006c35bc

- **Does:** Calls FUN_1001cf940 (end helper) only if the payload is not nil. The nil test uses `p1`, `p2` and `p4` (words 0, 1 and 3 in the caller), skipping `p3`.
- **Fields:** None.
- **Calls:** FUN_1001cf940.
- **Values:** Mask `0xf000000000000007` (Swift multi-payload spare bits), inverted and ANDed.
- **Unsure:** The exact nil encoding (inferred: Swift spare-bit empty pattern).

---

## FUN_1006c3838 @ 0x1006c3838

- **Does:** Same nil test as FUN_1006c35bc (words 0, 1 and 3). Calls FUN_1001cf898 (begin helper, inferred) if the payload is not nil.
- **Fields:** None.
- **Calls:** FUN_1001cf898.
- **Values:** Mask `0xf000000000000007`.
- **Unsure:** As for FUN_1006c35bc.

---

## FUN_1006c39f8 @ 0x1006c39f8

- **Does:** Array element getter for a Swift array of NSLayoutConstraint (inferred). Native storage: bounds-checks the index (trap if out of range) and returns the element. Bridged (`_CocoaArrayWrapper`) storage: calls FUN_1009a25d8. Stores the element in `*param_1` and returns a thunk pair (thunk_FUN_1006c3c84, param_1).
- **Fields:** None.
- **Calls:** FUN_1009a25d8, `_objc_retain_x8`.
- **Values:** Mask `0xc000000000000001` (bridged-storage test).
- **Unsure:** Exact element type (inferred NSLayoutConstraint from its use in FUN_1006c3d8c).

---

## FUN_1006c3d8c @ 0x1006c3d8c

- **Does:** Materialises an array for the NSLayoutConstraint type (inferred). Count from native storage (`+0x10`) or from `_CocoaArrayWrapper.endIndex`. Native: `_swift_arrayInitWithCopy`. Bridged: loops over indices, calling FUN_1006c39f8 for each.
- **Fields:** None.
- **Calls:** FUN_100005760, FUN_100005e48 (NSLayoutConstraint metadata), FUN_100027454, FUN_1006c39f8, `_CocoaArrayWrapper.endIndex`, `_swift_arrayInitWithCopy`.
- **Values:** Bit 62 for bridged test. Bit 63 flag `0x8000000000000000`.
- **Unsure:** Intent of the copy (inferred).

---

## FUN_1006c4780 @ 0x1006c4780

- **Does:** Picks one of two presentation paths by a feature flag. If the flag is off, calls FUN_1006a3314(0, 0, 0, 1). If on, calls FUN_1006a28bc(1, 0, 0).
- **Fields:** None.
- **Calls:** FUN_1000288a0, `FeatureFlags.isEnabled` (MusicUtilities feature), FUN_1006a3314, FUN_1006a28bc.
- **Values:** Argument patterns (0, 0, 0, 1) and (1, 0, 0).
- **Unsure:** Feature name. Both targets are not in this file.

---

## FUN_1006c5678 @ 0x1006c5678

- **Does:** Value-witness `initializeWithCopy` for one payload type (witness table DAT_1013310f0). Returns the destination. Called from FUN_1006b2d8c and FUN_1006b2fd8.
- **Fields:** None.
- **Calls:** `_swift_cvw_initWithCopy`.
- **Values:** None.
- **Unsure:** Which type (inferred: the 7-word mode payload).

---

## FUN_1006c56b0 @ 0x1006c56b0

- **Does:** Value-witness `destroy` for the same payload type as FUN_1006c5678. Returns its argument.
- **Fields:** None.
- **Calls:** `_swift_cvw_destroy`.
- **Values:** None.
- **Unsure:** Same as FUN_1006c5678.

---

## FUN_1006c5730 @ 0x1006c5730

- **Does:** Closure thunk. Reads four words from its context (`+0x10`, `+0x18`, `+0x20`, `+0x28`) and calls FUN_1006ba3f8 (presentQueue completion).
- **Fields:** Context words only.
- **Calls:** FUN_1006ba3f8.
- **Values:** None.
- **Unsure:** None significant.

---

## FUN_1006c573c @ 0x1006c573c

- **Does:** Closure thunk. Calls FUN_1006ba280 (queue layout install).
- **Fields:** None.
- **Calls:** FUN_1006ba280.
- **Values:** None.
- **Unsure:** None significant.

---

## FUN_1006c58f4 @ 0x1006c58f4

- **Does:** Reads the high byte of the second 16-bit register argument. If it is below 0xff (not the no-value sentinel), calls FUN_1006c5908.
- **Fields:** None.
- **Calls:** FUN_1006c5908 (not in file).
- **Values:** Sentinel 0xff.
- **Unsure:** FUN_1006c5908.

---

## FUN_1006c5978 @ 0x1006c5978

- **Does:** Destroys a value of the type given by metadata accessor `param_2`. Calls the accessor with 0, then the value-witness destroy (offset +8). Returns `param_1`. Called by FUN_1006bd460 to release the Click event.
- **Fields:** None.
- **Calls:** The accessor passed in, value-witness destroy.
- **Values:** Witness offset +8.
- **Unsure:** Exact type (inferred: MetricsEvent.Click).

---

## FUN_1006c7a1c @ 0x1006c7a1c

- **Does:** Closure body. Writes the captured word (`ctx+0x18`) into the object at `ctx+0x10`, offset `+0x48`. Inferred: the wrapper's done/state slot.
- **Fields:** Object `+0x48`.
- **Calls:** None.
- **Values:** None.
- **Unsure:** Which object and what the word means.

---

## FUN_1006c7c5c @ 0x1006c7c5c

- **Does:** Closure body. Copies captured `ctx+0x18` to object `+0x30`, captured `ctx+0x20` to `+0x38`, and the captured byte `ctx+0x28` to `+0x40`.
- **Fields:** Object `+0x30`, `+0x38`, `+0x40`.
- **Calls:** None.
- **Values:** None.
- **Unsure:** Object type. The layout is consistent with a stored 2-word value plus a flag.

---

## FUN_1006c7c74 @ 0x1006c7c74

- **Does:** Closure thunk. Calls FUN_1006c2e8c on `ctx+0x10`.
- **Fields:** Context word.
- **Calls:** FUN_1006c2e8c (not in file).
- **Values:** None.
- **Unsure:** FUN_1006c2e8c.

---

## FUN_1006c7fcc @ 0x1006c7fcc

- **Does:** Closure body. If `isViewLoaded` on `ctx+0x10` is non-zero, calls FUN_10069f494(0).
- **Fields:** Context word.
- **Calls:** `isViewLoaded`, FUN_10069f494.
- **Values:** Argument 0.
- **Unsure:** FUN_10069f494.

---

## FUN_1006c8000 @ 0x1006c8000

- **Does:** Closure thunk. Calls FUN_1006b21cc on `ctx+0x10`.
- **Fields:** Context word.
- **Calls:** FUN_1006b21cc (not in file).
- **Values:** None.
- **Unsure:** FUN_1006b21cc.

---

## FUN_1006c806c @ 0x1006c806c

- **Does:** Closure thunk. Calls FUN_1006aa3f8().
- **Fields:** None.
- **Calls:** FUN_1006aa3f8 (not in file).
- **Values:** None.
- **Unsure:** FUN_1006aa3f8.

---

## FUN_100772808 @ 0x100772808

- **Does:** Refreshes `squareMotionSnapshot` on NowPlayingContentView (self). If `squareMotionContainerView` exists: reads the Published `squareMotionState` into a Bool. Takes the container's `bounds`; if the flag is not 1, scales the size with `CGSize.scaled(param_3, param_4)`. Takes a snapshot (FUN_101024f00(container, 0)) and stores it with FUN_100773bfc. Returns `param_5` = 0.
- **Fields:** NowPlayingContentView `squareMotionContainerView`, `squareMotionState`, `squareMotionSnapshot`.
- **Calls:** `_swift_getKeyPath`, Combine Published read, FUN_10006c420, `CGSize.scaled`, `bounds`, FUN_101024f00, FUN_100773bfc.
- **Values:** Published compare to 1.
- **Unsure:** Published value meaning. FUN_101024f00 (probably a snapshot).

---

## FUN_100772938 @ 0x100772938

- **Does:** Pins the square motion snapshot (`param_1`) to the artwork view. If `squareMotionSnapshot` is nil, returns `param_1`. Otherwise, if the view has no superview, adds `artworkView` (via `UIView.forAutolayout`) and builds four equal-constant constraints (top, bottom, left, right against artworkView), then activates them.
- **Fields:** NowPlayingContentView `squareMotionSnapshot`, `artworkView`.
- **Calls:** `superview`, `UIView.forAutolayout` (MusicUtilities), `addSubview:`, `topAnchor`, `bottomAnchor`, `leftAnchor`, `rightAnchor`, `constraintEqualToAnchor:`, `activateConstraints:`, `_bridgeToObjectiveC`.
- **Values:** Four constraints (array count 4). Constants 0 (inferred from no constant argument).
- **Unsure:** The `addSubview:` receiver is the nil superview as decompiled, so that call would do nothing. Likely a decompile artifact, but worth checking. Whether the intended superview is the content view (inferred).

---

## FUN_10077e398 @ 0x10077e398

- **Does:** Starts a wrapper forward. Clears the done flag (`+0x48` = 0). Runs the immediate closure at `+0x18` now. Adds the animation closure pair at `+0x28/+0x30` with `addModifiedAnimations(reason 1, ...)`. Starts the animator at `+0x10` after the delay in `+0x38`. Attaches a completion block capturing (self, param_1, param_2) via FUN_101016be0.
- **Fields:** Wrapper `+0x10` animator, `+0x18/+0x20` immediate closure, `+0x28/+0x30` animation closure, `+0x38` forward delay, `+0x48` done flag.
- **Calls:** FUN_101016be0 (inferred `addCompletion:`), `__Block_copy` / `__Block_release`, `addModifiedAnimations(with:animations:)` (MusicUtilities), FUN_10102dc00 (inferred `startAnimation(afterDelay:)`).
- **Values:** Reason 1. Flag 0.
- **Unsure:** Completion block body. FUN_101016be0 receiver.

---

## FUN_10077e4e0 @ 0x10077e4e0

- **Does:** Starts a wrapper in reverse. Same as FUN_10077e398 with the roles swapped: immediate closure `+0x28`, animation closure `+0x18/+0x20`, delay `+0x40` (0 at allocation, so 0 s).
- **Fields:** Wrapper `+0x10`, `+0x18`, `+0x20`, `+0x28`, `+0x40`, `+0x48`.
- **Calls:** As FUN_10077e398, with FUN_100780e44 as the block invoke.
- **Values:** Reason 1. Flag 0. Delay from `+0x40`.
- **Unsure:** As FUN_10077e398.

---

## FUN_10077e670 @ 0x10077e670

- **Does:** Builds a debug description string for AnimationData: the 20-character literal "<NPQVC.AnimationData " (inferred), then a printed value, then " mode=", then the mode name, then ">". Mode name from the tag at `+0x50`: 0 is "queue", 1 is "lyrics", 2 or 3 is "regular". The name is "nil" when the words at `+0x38`, `+0x40`, `+0x50` are the empty pattern.
- **Fields:** AnimationData `+0x38`, `+0x40`, `+0x50`.
- **Calls:** `String.append`, `String._StringGuts.grow`, `_print_unlocked`.
- **Values:** Tag shift 0x3e. Mask `0xf000000000000007`.
- **Unsure:** The printed value (inferred: object identity).

---

## FUN_10077eab4 @ 0x10077eab4

- **Does:** Advances AnimationData one step. Toggles the reversed flag (`+0x30`). Then handles two wrappers, at `+0x20` and `+0x28`:
  - If the wrapper's animator `state` is 0 (inactive) and its done flag `+0x48` is 1: decrements `count` (`+0x10`). When the count becomes 2, runs and clears the completion array (`+0x18`). Then starts forward (FUN_10077e398, if reversed flag = 0) or reversed (FUN_10077e4e0, if reversed flag = 1).
  - If inactive but not done: logs the matching "...starting" or "...reversing" message, without restarting.
  - If the animator is not inactive: FUN_1010203c0 (query) and FUN_10102aca0 (set, with `!result`), inferred as pause, continue or reverse.
  - Logs three strings with `%{public}s`.
- **Fields:** `count` `+0x10`, completions `+0x18`, wrapper A `+0x20`, wrapper B `+0x28`, reversed `+0x30`, done flag `+0x48` on each wrapper.
- **Calls:** FUN_100005f84, FUN_10077dbbc, FUN_100012840, FUN_10077e670, FUN_10077e398, FUN_10077e4e0, FUN_1010203c0, FUN_10102aca0, `UIViewPropertyAnimator.state`, `__os_log_impl`, `os_log_type_enabled`, `swift_arrayDestroy`.
- **Values:** Count threshold 2. Log format "%{public}s %{public}s %{public}s". Log header bytes 0x8220302.
- **Unsure:**
  - Log labels are mixed between the two tracks. Block 1 logs "Position: starting reversed" and "Opacity: starting reversed". Block 2 logs "Opacity: starting" and "Opacity: reversing". Assuming `+0x20` is position and `+0x28` is opacity is inferred.
  - Some decompiled strings are truncated (for example "ve but not complete").
  - The meaning of the count value 2.
  - FUN_1010203c0 and FUN_10102aca0.

---

## FUN_10077f4b0 @ 0x10077f4b0

- **Does:** Returns the type metadata pointer `0x101445800`, for the 0x70-byte group class (inferred). Called by FUN_1006b85bc.
- **Fields:** None.
- **Calls:** `_objc_opt_self` (replaced by injection).
- **Values:** Metadata address `0x101445800`.
- **Unsure:** Class name.

---

## FUN_10077f4d4 @ 0x10077f4d4

- **Does:** Returns the type metadata pointer `0x101445970`, for the 0x49-byte wrapper class (inferred). Called by FUN_1006b85bc for both wrappers.
- **Fields:** None.
- **Calls:** `_objc_opt_self` (replaced by injection).
- **Values:** Metadata address `0x101445970`.
- **Unsure:** Class name.

---

## Summary

Animations found in this file (all in the Now Playing queue and lyrics panel open/close path):

1. **Dismiss the queue or lyrics panel (FUN_1006b74a0).**
   - Reduce Motion on: the controls view cross-dissolves for 0.3 s (options 0x500000, inferred CrossDissolve).
   - Normal: a two-track animation driven by AnimationData. Forward starts the spring track after 0.07 s and the bezier track with its own delay; reverse starts with delay 0 (both from the wrappers). The group comes from FUN_1006b85bc, whose callers are not in this batch, so linking the two is inferred.
   - Reversal while running: FUN_10077eab4 reverses the in-flight animation.

2. **Open/close motion group (FUN_1006b85bc).**
   - Spring track (mass 1, stiffness 450, damping 45, zero velocity, inferred overdamped: critical damping is 2·√450 ≈ 42.4, so 45 gives no overshoot, computed). The spring moves a CGAffineTransform onto the view: scale 0.9, or scale 0.95 after translating down by the content layout guide's height when the target mode is regular and `layoutType` != 3. Delay 0.07 s when the target is queue or lyrics, 0 when regular.
   - Bezier track (ease-in-out, control points (0.42, 0) and (0.58, 1)) runs for 0.3 s to a regular target, or 0.18 s to a queue or lyrics target. Its delay comes from a table not in this file. Its property is not named here (opacity inferred from log names).
   - Both tracks go into one group with a completion.

3. **Square motion fade-in (FUN_1006b9ed8).** `UIView.animate` for 0.2 s after a 0.15 s delay, options 0, fading `squareMotionSnapshot` in. Otherwise the view's alpha is set to 1.0 (inferred: the fade-in is for a non-iPad or enabled case).

4. **AnimationData driver (FUN_10077eab4, FUN_10077e398, FUN_10077e4e0).** Forward and reverse starts of the two wrappers, with the forward delay at `+0x38` (0.07 s for the spring wrapper) and reverse delay at `+0x40` (0 s).

5. **Non-animated state changes.** Queue install (FUN_1006ba280), presentQueue completion (FUN_1006ba3f8), and the dismiss teardown when no animation is needed (end of FUN_1006b74a0). These move views and constraints but do not animate.

Key addresses:
- 0x1006b74a0 (dismissQueue, the main entry)
- 0x1006b85bc (open/close motion group: spring, bezier, timings)
- 0x1006b9ed8 (square motion fade: 0.2 s, delay 0.15 s)
- 0x10077eab4 (AnimationData driver and reversal)
- 0x10077e398 and 0x10077e4e0 (forward and reverse wrapper start)
- 0x1006ba280 and 0x1006ba3f8 (queue install and presentQueue completion)
- 0x1006bbfc0 and 0x1006bd460 (analytics page and click)

Things to check on a device or a second decompile: the callers of FUN_1006b85bc and FUN_1006b8f0c (not in this batch), the `DAT_101114a40` delay table, and the selector names behind FUN_10101e180, FUN_10101e6a0, FUN_10102f500 and FUN_10102dc00.
