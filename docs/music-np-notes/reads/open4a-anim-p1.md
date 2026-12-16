# open4a-anim-p1

Source: /home/user/ghidra-out/batches/open4a/anim-p1.c (2123 lines, read in full, 22 function blocks, in file order).

Scope notes:
- `unaff_x20` is Swift self (the controls view controller in the large functions). `_TtC5Music...::field` names are ivars as Ghidra names them; the numeric offsets are not in the file.
- `objc_stub::sel` is an ObjC message send. `thunk_FUN_...` is a thunk to the named body.
- Many callees are not in this batch. They are listed by name and marked "body not in batch".
- This batch does NOT contain the Queue or Lyrics present/dismiss animators. Those are at 0x1006ab080 (queue present) and 0x1006ad080 (lyrics present) per the PLAN notes, in other batches. What this batch holds is the controls mode change (FUN_1001b4fe0), the queue-mode badge update (FUN_1001be738), a motion-artwork gate (FUN_100198444), and lazy-metadata and helper plumbing.

Decoded literals used below (decoded by hand from the hex in the file, so they can be checked):
- 0x3fd3333333333333 = 0.3
- 0x3fc70a3d70a3d70a = 0.18
- 0x3fdae147ae147ae1 = 0.42
- 0x3fe28f5c28f5c28f = 0.58
- 0x3ff0000000000000 = 1.0
- 0x407c200000000000 = 450.0
- 0x4046800000000000 = 45.0
- 0x4024000000000000 = 10.0
- 0x500000 = UIViewAnimationOptionTransitionCrossDissolve (5 << 20; inferred from UIKit's option values)
- 0x312e746165706572 = "repeat.1"; 0x746165706572 = "repeat"; 0x656c6666756873 = "shuffle"; 0x7974696e69666e69 = "infinity" (SF Symbol names)

---

## 0x100005760 FUN_100005760 (lazy type metadata cell)
- Does: if the cache cell `*param_1` is 0 or has bit 0 set (not yet resolved), resolves a type from its mangled name (relative pointer in `param_2`) with `_swift_getTypeByMangledNameInContext2` and stores it in the cell. Otherwise returns the cached value.
- Fields: none (writes the cache cell).
- Calls: `_swift_getTypeByMangledNameInContext2`.
- Values: none.
- Unsure: which type each call site caches. Not animation.

## 0x100005e48 FUN_100005e48 (lazy ObjC class metadata)
- Does: if `*param_2` is 0, stores `_swift_getObjCClassMetadata(*param_3)` there; otherwise returns.
- Fields: none.
- Calls: `_swift_getObjCClassMetadata`, `_objc_opt_self` (replaced by an injection in Ghidra).
- Values: none.
- Unsure: the class; call sites name `MPPropertySet` (in FUN_1000236c8). Not animation.

## 0x100005f84 FUN_100005f84 (generic value load)
- Does: if the metadata's flag byte (metadata - 8, offset +0x52, bit 1) is set, returns `*param_2` (indirect load). Otherwise returns `param_2` unchanged.
- Fields: none.
- Calls: none.
- Values: flag byte +0x52, bit 1.
- Unsure: which value witness uses it. Not animation.

## 0x100008748 FUN_100008748 (generic destroy)
- Does: if the same flag bit (+0x52, bit 1) is clear, calls the destroy witness in the metadata vtable at +8 (of `param_1[3]`). If set, calls `_swift_release(*param_1)`.
- Fields: none.
- Calls: `_swift_release`; an indirect call through the metadata vtable (+8).
- Values: flag byte +0x52, bit 1; vtable slot +8.
- Unsure: nothing further. Not animation.

## 0x100008ed8 FUN_100008ed8 (lazy witness table, String)
- Does: caches the witness table for the String-like type (`PTR___sSSSysMc`, `PTR___sSSN`) in `DAT_101425910` on first use.
- Fields: `DAT_101425910`.
- Calls: `_swift_getWitnessTable`.
- Values: none.
- Unsure: none. Not animation.

## 0x10000ab18 FUN_10000ab18 (address inside a box)
- Does: if the metadata word at +0x50 has bit 17 set, returns `*param_1` plus the value offset (after the 16-byte header, rounded by the alignment mask from the low byte). Otherwise returns `param_1` unchanged.
- Fields: none.
- Calls: none.
- Values: bit 17 of the word at +0x50; the alignment byte is its low 8 bits.
- Unsure: the flag's exact meaning (inferred from the arithmetic: "value is stored in a box"). Not animation.

## 0x100011eb4 UserDefault wrappedValue init (MusicUtilities)
- Does: builds two heap closure contexts, each holding three captured values (`param_5..7`), and calls `FUN_100011f98` with a getter thunk (`FUN_100e3b2b0`) and a setter thunk (`FUN_10002ac08`). This is the initializer of a settings-backed property wrapper.
- Fields: none.
- Calls: `_swift_allocObject`, `FUN_100011f98` (body not in batch), `FUN_100e3b2b0`, `FUN_10002ac08` (bodies not in batch).
- Values: context size 0x28; alignment mask 7.
- Unsure: which key or setting it wraps (not named here). Not animation.

## 0x100012840 FUN_100012840 (bridged string read)
- Does: calls `FUN_10000d9d0` on `param_1`/`param_2`. If that returns 0, it retains `param_2` as a bridge object and stores the value in a temp, advancing the cursor `*param_3` by 0x20 when it is non-null. If it returns non-zero, it stores the object type. Then it destroys the temp with `FUN_100008748` and returns the first word.
- Fields: none.
- Calls: `FUN_10000d9d0`, `FUN_10000e7cc`, `FUN_100008748`, `_swift_bridgeObjectRetain`, `_swift_getObjectType` (`FUN_10000d9d0` body not in batch).
- Values: 0x20 cursor step.
- Unsure: what the `FUN_10000d9d0` test checks. Not animation.

## 0x10002164c FUN_10002164c (array reserve for one more element)
- Does: makes the array in `*unaff_x20` able to take `param_1` elements. If the buffer is shared or too small, it creates a new buffer with `_consumeAndCreateNew` and stores it back.
- Fields: array storage through `unaff_x20`.
- Calls: `_swift_isUniquelyReferenced_nonNull_bridgeObject`, `__ss18_CocoaArrayWrapperV8endIndexSivg`, `_consumeAndCreateNew...`.
- Values: none.
- Unsure: caller is FUN_10069a140 (not in batch). Not animation.

## 0x1000236c8 FUN_1000236c8 (MPPropertySet builder)
- Does: builds a MediaPlayer `MPPropertySet` for a model kind taken from the low byte of `param_1`, then returns it. Kind 0: returns `param_1` (after a trap check). Kind 1: builds a set for a song in a playlist (generic song, playlist-entry position, playlist-entry song, TV episode, movie) and combines it with the base `DAT_10143a3e0`. Kind 2: builds the generic song, album, movie, TV season, playlist and radio station sets and combines them with the base. Kind 3: builds the generic album, album artist, representative song and artist sets and returns. Any other kind: builds song-with-album-and-asset sets (local file asset, store asset) and returns.
- Fields: none on self. Reads lazily initialised globals (`DAT_10143a3d8`, `DAT_10143a3e0`, `DAT_10143a3e8`, `DAT_10143a3f0`) and property-name globals `PTR__MPModelProperty*`, `PTR__MPModelRelationship*`.
- Calls: `objc_stub::propertySetWithProperties:`, `initWithProperties:relationships:`, `propertySetByCombiningWithPropertySet:`, `_swift_allocObject`, `_swift_initStackObject`, `_swift_arrayDestroy`, `FUN_100025a84`, `FUN_100025ddc`, `FUN_1000f5e60`, `FUN_100005760`, many `_swift_release_xN`.
- Values: no numeric model values; the 0x10..0x90 sizes are Swift array layouts.
- Unsure: the kind names are inferred from the property names used in each branch. Not animation.

## 0x100027454 FUN_100027454 (lazy witness table)
- Does: if `*param_1` is 0, stores `_swift_getWitnessTable(param_4, FUN_100005bbc(param_2, param_3))` there.
- Fields: `*param_1` cache cell.
- Calls: `FUN_100005bbc` (body not in batch), `_swift_getWitnessTable`.
- Values: none.
- Unsure: type. Not animation.

## 0x1000288a0 FUN_1000288a0 (lazy witness table, MusicUtilities feature key)
- Does: caches the witness table for the MusicUtilities `Feature` key enum (`Feature.Flags` key) in `DAT_10142efa0`.
- Fields: `DAT_10142efa0`.
- Calls: `_swift_getWitnessTable`.
- Values: none.
- Unsure: none. Not animation.

## 0x10002d2cc FeatureKey.isEnabled getter (MusicUtilities)
- Does: wraps the key (`param_1`, `param_2`) into an existential box with `FUN_10002aba4`, calls the key's protocol accessor through the metadata vtable at +0x10, then calls `FeatureFlags.isEnabled(_:)` on that box. It releases the box and returns the Bool in bit 0.
- Fields: none.
- Calls: `FUN_10002aba4`, `FUN_100008748`, `__s12FeatureFlags02isA7EnabledySbAA0aB3Key_pF`.
- Values: none.
- Unsure: which feature. Not animation, but its result gates the motion-artwork path in FUN_100198444.

## 0x10002e290 NSUserDefaults subscript setter (MusicUtilities)
- Does: generic setter for a `RawRepresentable` key with an optional-String raw value. It calls `FUN_100021fd8` and then forwards to the value's witness at vtable +8 on metadata `param_3`.
- Fields: none on self.
- Calls: `FUN_100021fd8` (body not in batch).
- Values: none.
- Unsure: the stored value type. Not animation.

## 0x10003c36c MetricsReportingController.shared accessor
- Does: runs `_swift_once(FUN_10003c3bc)` on first use and returns the address of the shared instance.
- Fields: `DAT_101454c48` (once token).
- Calls: `_swift_once`.
- Values: none.
- Unsure: none. Not animation.

## 0x100049454 FUN_100049454 (tag test)
- Does: returns `param_1` if `param_2 == -1`, otherwise 0. A tag test on a stored byte.
- Fields: none.
- Calls: none.
- Values: -1 as the tag.
- Unsure: what the -1 tag means at its call sites. Not animation.

## 0x100068cb4 FUN_100068cb4 (40-byte copy)
- Does: copies five 8-byte words from `param_1` to `param_2` and returns `param_2`.
- Fields: none.
- Calls: none.
- Values: 40 bytes (0x28).
- Unsure: which value it copies (its caller, FUN_1006bd460, is not in batch). Not animation.

## 0x10007d790 FUN_10007d790 (array grow and copy)
- Does: sizes a new buffer for 16-byte elements from `param_2` and the old count, using `_malloc_size` for the usable capacity. It moves or copies the elements, sets the new count, and releases the old buffer.
- Fields: array header; count at +0x10, capacity word at +0x18, elements from +0x20.
- Calls: `FUN_100005760`, `_malloc_size`, `_memmove`, `_swift_allocObject`, `_swift_arrayInitWithCopy`, `_swift_bridgeObjectRelease`.
- Values: element stride 0x10; header 0x20; trap on a negative size.
- Unsure: element type (caller FUN_10085891c not in batch). Not animation.

## 0x1000f5e60 FUN_1000f5e60 (metadata witness call)
- Does: resolves metadata with `FUN_100005760`, calls the witness at vtable +8 on `param_1`, and returns `param_1`.
- Fields: none.
- Calls: `FUN_100005760`.
- Values: vtable slot +8.
- Unsure: which witness (inferred: initialize-with-copy). Not animation.

## 0x100198444 motion-artwork gate (NowPlayingControlsViewController)
- Does: returns whether the motion (animated) artwork should show, as a Bool. Steps, in order:
  1. Feature key case 0xd must be enabled, or return 0.
  2. Build the `motionDetailTall` value of `EditorialVideoArtworkFlavor`. If the controls VC's `availableMotionData` is non-empty, check the flavor against it with `FUN_1005bdf38`. If that is true, call the flavor's method through the metadata vtable (+8).
  3. If `isAnimatingDismissal` is set, return 0.
  4. Check feature key 0xd again on the field `splaweArtworkView` (name as Ghidra gives it). If disabled, return 0.
  5. Return 0 if Reduce Motion or Invert Colors is on, or if `traitCollection.accessibilityContrast == 1`.
  6. Otherwise return the byte at `NowPlayingArtworkView::state + 2` of the object in the variable `self`.
- Fields: `availableMotionData` (array; count at +0x10), `isAnimatingDismissal` (byte), `splaweArtworkView` (object, passed as the receiver of the second feature check), `NowPlayingArtworkView::state` (+2 byte).
- Calls: `__s16MusicKitInternal27EditorialVideoArtworkFlavorVMa`, `...motionDetailTallACvgZ`, `FUN_1005bdf38` (body not in batch), `FUN_1000288a0`, the FeatureKey.isEnabled getter (`0x10002d2cc`), `_UIAccessibilityIsReduceMotionEnabled`, `_UIAccessibilityIsInvertColorsEnabled`, `objc_stub::traitCollection`, `objc_stub::accessibilityContrast`, `_swift_bridgeObjectRetain/Release`, `_chkstk_darwin`.
- Values: feature case 0xd (13); accessibilityContrast compared with 1; state byte at +2; 0x0d stored in two locals.
- Unsure:
  - `self` is reassigned from the return of `_swift_bridgeObjectRelease` (a decompiler artefact), so the object in step 5 and 6 may not be the controls VC.
  - The second feature check passes a field value as the key receiver; it may be a different flag.
  - UIKit's `UIAccessibilityContrast` has Unspecified = 0, Normal = 1, High = 2. The code returns 0 when the value is 1, which reads as "normal", not "high". Either the check is inverted or the enum here differs.
  - Meaning of the returned state byte. Not an animation; it decides whether the motion artwork is shown.

## 0x1001b4fe0 controls mode change (animated or not)
- Does: sets the controls VC's mode byte to `param_1 & 0xff`, then updates the controls for that mode. `param_2` bit 0 means animated. If the mode is unchanged it returns `param_1` at once.
  - Reduce Motion and animated: a `UIView.transition` cross-dissolve of the whole controls view, 0.3 s, animations block `FUN_1001d039c` (which captures self and the mode byte; the store of the mode is inside it, inferred). Returns 0.
  - Otherwise it computes `bVar16` = animated AND the window scene is not foreground-active (or there is no window or scene). It stores the new mode and calls `FUN_1001baf88` (body not in batch). It resets `artworkTopOffset` to 0, and if the old value was non-zero, calls `FUN_1001b4994` (body not in batch).
  - It builds an array of six views: `timeControl`, `volumeSlider`, `playingItemAudioTraitButton`, `leftButton`, `playPauseStopButton`, `rightButton`. It appends `smartTransitionIndicatorView` and `singIndicatorView` when they are non-nil.
  - Alpha branch by old and new mode (the mode-to-branch mapping is inferred):
    - Entering mode 3, not animated: `setAlpha:0` on each view in the array.
    - Leaving mode 3, not animated: `setAlpha:1.0` on each.
    - Animated: a `UIViewPropertyAnimator` (duration 0.18, control points (0.42, 0) and (0.58, 1.0)) with `addCompletion` and `startAnimation`. The completion block is `thunk_FUN_1001d046c` when leaving mode 3, or `FUN_1001d0394` when entering mode 3 (both bodies not in batch; they capture the array, and their alpha effect is inferred).
  - Layout: `setNeedsLayout` and `layoutIfNeeded` on the controls view, a few paths only. Other paths call `FUN_101027520`, `FUN_1001cb244`, `FUN_1001cd204`, `FUN_1001cacb8`, `FUN_1001b7cd0` (bodies not in batch).
  - Spring path (when `bVar16` is set and the layout branch asks for it): `UISpringTimingParameters` (mass 1.0, stiffness 450, damping 45, initial velocity 0,0) then `UIViewPropertyAnimator` with duration 0 (inferred: the spring sets the length), block `thunk_FUN_1001cfd9c` (captures self), `startAnimation`.
  - At the end it calls `MPVolumeHUDController`'s shared getter (`objc_stub::FUN_10102cec0`) and `FUN_1010299a0` on it (unsure what that does), then releases and returns 0.
- Fields: `MusicNowPlayingControlsViewController::mode` (byte), `artworkTopOffset` (Double), `timeControl`, `volumeSlider`, `playingItemAudioTraitButton`, `leftButton`, `playPauseStopButton`, `rightButton`, `smartTransitionIndicatorView`, `singIndicatorView`, `contentView` (weak, read in one path), `view`, `isAnimatingDismissal`, `areControlsHidden`, `shouldUseCollapsedModeInCompactExtended`, `queueModeBadgeMaskLayer`.
- Calls: `FUN_100005760`, `FUN_10007c4cc`, `FUN_1000f2288`, `FUN_1001b4994`, `FUN_1001b66b0`, `FUN_1001b698c`, `FUN_1001b6cc8`, `FUN_1001b7cd0`, `FUN_1001baf88`, `FUN_1001cacb8`, `FUN_1001cb244`, `FUN_1001cd204`, `FUN_1001d0394`, `FUN_1001d039c`, `thunk_FUN_1001d046c`, `thunk_FUN_1001cfd9c`, `FUN_10005604c` (block helper), `FUN_10102f500` (UIView transition), `FUN_10101e180` (UIViewPropertyAnimator with control points), `FUN_10101e6a0` (UISpringTimingParameters), `FUN_10101e1c0` (UIViewPropertyAnimator with timing parameters), `FUN_101016b00` (addCompletion), `startAnimation`, `setAlpha:`, `setNeedsLayout`, `layoutIfNeeded`, `view`, `window`, `windowScene`, `activationState`, `_UIAccessibilityIsReduceMotionEnabled`, `FUN_101027520`, `FUN_10102cec0`, `FUN_1010299a0`, `__Block_copy/__Block_release`, `_swift_unknownObjectWeak*`.
- Values:
  - Reduce Motion transition: 0.3 s; options 0x500000 (cross dissolve).
  - Animator: duration 0.18; control points (0.42, 0) and (0.58, 1.0).
  - Spring: mass 1.0; stiffness 450; damping 45; initial velocity (0, 0); duration 0.
  - Alpha: 0 and 1.0 on the 6 to 8 views.
  - `activationState == 2` is foreground-active (UIKit value).
- Unsure:
  - The mode-to-branch map is a goto web in Ghidra; the mode numbers 0 to 3 are not named here. The notes' enum (regular, collapsed, collapsedExtended, compactSplitView, splitView) may map 0 to 3 in order (inferred).
  - `bVar16` is named "active" here but is true when animated and the scene is NOT foreground-active. The name may be inverted, and the spring path may be gated on that (inferred).
  - The alpha-animator completion bodies (`thunk_FUN_1001d046c`, `FUN_1001d0394`) and the reduce-motion block (`FUN_1001d039c`) are not in the batch, so the exact alpha and frame changes are not confirmed.
  - The `FUN_1010299a0` call on the volume HUD is not understood.
  - Return value is `_swift_release_x27(0)`, not checked.

## 0x1001be738 queue-mode badge update
- Does: updates the queue-mode badge image and the queue button's layer for the playing item's repeat and shuffle state, and sets its visibility. No animation here.
  - Returns 0 at once if there is no nowPlaying object or no tracklist.
  - Image: if `repeatType == 1`, use SF Symbol "repeat.1"; if `shuffleType != 0`, use "shuffle"; if neither and `repeatType == 2`, use "repeat". Otherwise hide the badge, clear its image, and set the queue button layer through `FUN_101029220(layer, 0)`, then return.
  - A special path for one tracklist kind uses "infinity" with `systemImageNamed:withConfiguration:` (point size 10, third argument 3); the image is then set with content mode 4 (center). Other images use content mode 1 (aspect fit).
  - Visibility: if `FUN_10069c590(currentLayoutType)` is true, the badge is hidden; otherwise it follows `queueButton.isSelected`.
  - Last step: `FUN_101029220(layer, 0 or isHidden)` on the queue button layer.
- Fields: `nowPlaying`, `currentLayoutType` (byte), `queueModeBadgeView`, `queueButton`, `queueModeBadgeMaskLayer`.
- Calls: `FUN_10069c590`, `FUN_1000f2288`, `FUN_10101f8e0`, `FUN_101016780`, `FUN_101019300` (symbol config), `FUN_101020580`, `FUN_10101d580`, `FUN_101029220`, `objc_stub::systemImageNamed:`, `systemImageNamed:withConfiguration:`, `setImage:`, `setHidden:`, `setContentMode:`, `isSelected`, `isHidden`, `layer`, `tracklist`, `playingItem`, `repeatType`, `shuffleType`.
- Values:
  - Symbol point size 10.0 (0x4024000000000000); the third config argument is 7 (weight or scale code; unsure which).
  - "infinity" path: third argument 3.
  - Content modes 1 (aspect fit) and 4 (center).
  - Repeat code 1 = repeat one, 2 = repeat all (inferred).
- Unsure:
  - At the end the second argument to `FUN_101029220` comes out 0 on every path (the test of `isHidden` leaves it 0 when the badge is visible; inferred, worth re-checking).
  - `FUN_101029220` (set on the layer) may be what animates; its body is not in the batch.
  - Exact meaning of `FUN_10069c590` and `FUN_101016780 == 3`.

---

## Summary

Animations found in this batch:

1. Controls mode change crossfade and reposition (FUN_1001b4fe0, 0x1001b4fe0).
   - Reduce Motion, animated: the whole controls view cross-dissolves for 0.3 s (options 0x500000) through block FUN_1001d039c (0x1001d039c). Mode change happens inside.
   - Otherwise, the six transport and time views (timeControl, volumeSlider, audio-trait button, left, play/pause, right) and the smart-transition and sing indicator views fade in or out. Entering mode 3 goes from alpha 1 to 0; leaving it goes from 0 to 1. Animated, the fade is a UIViewPropertyAnimator of 0.18 s with control points (0.42, 0), (0.58, 1.0). Not animated, the alpha change is instant.
   - Layout: a spring (mass 1, stiffness 450, damping 45, duration 0, block thunk_FUN_1001cfd9c) on the controls layout path. Where it moves to is in bodies not in this batch (FUN_1001b4994, FUN_1001cd204, FUN_1001cb244, FUN_101027520, FUN_1001b7cd0).
   - artworkTopOffset is reset to 0 on each change; a non-zero old value triggers FUN_1001b4994.
   - From where to where: mode-specific frames are not in this batch, so the start and end positions are not confirmed. The fades go between alpha 0 and 1.0.
   - Callers FUN_1006b2d8c and FUN_1006b2fd8 may be the queue or lyrics open and close paths (inferred; not checked).
2. Queue-mode badge (FUN_1001be738, 0x1001be738). No animation in this function. It sets the symbol, content mode and visibility of the badge and the queue button layer. The layer call FUN_101029220 may animate, but its body is not in the batch.
3. Motion-artwork gate (FUN_100198444, 0x100198444). No animation. It decides whether the tall motion artwork is shown (Reduce Motion, Invert Colors, accessibility contrast and dismissal all turn it off).

Most important addresses:
- 0x1001b4fe0: controls mode change (the animation logic).
- 0x1001be738: queue-mode badge update.
- 0x100198444: motion-artwork gate.
- 0x1001d039c, 0x1001d0394, 0x1001d046c (thunk), 0x1001cfd9c (thunk): animation blocks and completions. Their bodies are not in this batch and are the first thing to fetch.
- 0x10002d2cc: FeatureKey.isEnabled getter, which gates both the motion path and the reduce-motion path.
- 0x1000236c8: MPPropertySet builder (not animation).
