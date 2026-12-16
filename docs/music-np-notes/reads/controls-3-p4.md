# controls-3-p4 — notes on FUN_1001a27a8

Source: /home/user/ghidra-out/batches/small/controls-3-p4.c (1899 lines, read in full). One function, `FUN_1001a27a8 @ 0x1001a27a8` (level 2), called by `FUN_1001a6930`. The input has no method name; the class is inferred from the `MusicNowPlayingControlsViewController::` field symbols used throughout.

## 0x1001a27a8 MusicNowPlayingControlsViewController::FUN_1001a27a8

**Does:** This is a layout pass for the Now Playing controls view. It takes a Swift self (`unaff_x20`), a 16-byte argument (`param_2`), three doubles (`param_3..5`, used as a rect's remaining components via CGRect helpers), and a pointer to a layout-slot array `param_6` (doubles indexed up to 0x31). It writes its results to an output array `param_1` (slots 0x0..0x73). Steps as the code runs:
(1) Read `currentLayoutType` into `bVar4` and `mode` into `uVar23`; trap if `view` is nil; get the UI layout direction (`IVar15`) and display scale; copy `param_6[0..3]` to be re-emitted at the end.
(2) Vertical frame: take the view bounds, compute a top `dVar28 = MinY + param_6[0x28]`, centre a rect with `centeringAlong`, build edge insets (`-param_6[0x29]`, all edges and bottom), and clamp the top against the safe-area bar region's MinY (`max(MaxY, barMinY)`), then inset by `(top - minY)` on the top edge.
(3) Branch on `currentLayoutType`:
  - type 0: single row, width-driven (`uniform(width + 2*param_6[0x1d])`), then jumps to the shared tail `LAB_1001a2c8c`.
  - type 1: main path. Two flags, `bVar1 = 600 < param_5` and `bVar13 = param_4/param_5 < 2`. If either is true, a stacked vertical layout is used with `param_6[0x20]` and `param_6[0xd]`; otherwise a bounds-based layout. Horizontal width is `width - param_6[0x21]`, split in halves and clamped by `param_6[0x10]`; the default spacing `34.0` is replaced by `local_328` (`param_6[0x1c]`) when `local_328*3 + 2*dVar34 <= dVar83`.
  - type 2: top-aligned, width-driven, goes to `LAB_1001a2c8c`.
  - type 3 and above: width-driven, centred horizontally; `uVar23 == 4` picks `applyingLayoutDirection` over `centeringAlong(1)`.
(4) Titles and font: `FUN_1001b33e8(0)` returns an object whose font is set to `UIFont` of size `param_6[0x11]` with `UIFontWeightSemibold`; the `titlesStackView` lazy object gets `UIFontWeightRegular` at the same size. `sizeThatFits:` is then called on `titlesStackView`. For `mode` 1 or 2 both font slots are reset to 0.
(5) Button list: a 3-element Swift array (allocated at 0x38 bytes, count header 3, capacity tag 7) holds `FUN_1001af068()`, `FUN_1001af864()`, and `reactionButton`. Each element that is not `isHidden` is appended; the code then iterates over the array.
(6) Button row: with an empty array, a single horizontal path (RTL when `IVar15 == 1`). Otherwise the loop steps along x by `param_6[0x14]` plus gap `param_6[0x2c]` (gap skipped for the first item), and an inner loop skips items that are `favoriteSystemButton`, `contextSystemButton` or a UIControl-typed entry (inferred from class checks against `UIControl`), gated on `reactionButton != nil`.
(7) `timeControl` and `volumeSlider` each get a call `FUN_10102e7a0(control, dVar34)`.
(8) `bVar4 == 1` branch: reads the slider's `Specs.barHeight` and centres the time control vertically. The vertical offset uses `30.0`, `40.0`, `40.0` and `0.5` (stacked case), or `/ 4.75` (other case). Then `routeSharePlayTogetherControl` gets `sizeThatFits:` and `routeLabel` gets `sizeThatFits:`.
(9) Other branches (`bVar4` 0, 2, 3+): the same SharePlay and routeLabel sizing with x computed from `param_6[0xd]`, `param_6[0x31]`, `param_6[0x30]` and `param_6[0x25]`. Mode 3 uses the other x-side.
(10) Time row: `elapsedTimeLabel` and `liveLabel` are positioned by `FUN_10030893c(0)` (flag read at `+0x68`); a vertical gap test against `param_6[0x1b]`, `param_6[0x1a]` and `param_6[0x26]` decides whether the time row shifts.
(11) Mode-specific trims: `mode` 1 or 2 uses the `shouldUseCollapsedModeInCompactExtended` / `attributionView` path; mode 3 uses `isHidden(attributionView)` and adds `param_6[0x1f] + param_6[0xc]`.
(12) Trailing controls: `playingItemAudioTraitButton` gets `sizeThatFits:`. `smartTransitionIndicatorView` and `singIndicatorView` are sized when non-nil. `attributionView` is sized with `sizeThatFits:` (offset `0x48` or `0x28` from `param_6`, `param_6[0x1e]` subtracted).
(13) Coordinate conversion: when `timeControl`'s or `attributionView`'s superview is not a `UIView`, `convertRect:toCoordinateSpace:` is applied. Artwork: if `artworkView` is non-nil, not `isBeingDonated`, and not `deferArtworkModeUpdates`, the motion-background path runs when `nowPlayingShouldShowMotionBackground == 1`, `uVar23 < 5`, and mode bit `0x19` is set (modes 0, 3, 4); otherwise `FUN_10101a160` is used.
(14) Feature gates: `FeatureFlags` `isEnabled` for `MusicUtilities.Feature` is checked twice. The first gate reads `view.bounds` and sets `dVar81/86/1d8`. The second gate (when on) calls `setFrame:` on `splaweArtworkView` and `FUN_101025340` / `FUN_101020dc0`, then computes x/y from `layoutType`. When off it jumps to `LAB_1001a6460`.
(15) Output: copies inputs to `param_1[0..3]`, then writes about 100 computed rects and scalars to `param_1[5..0x73]` (for example `param_1[0x19..0x1c]` from `local_1f0/2d8/270/278`, `param_1[0x44..0x45]` from `local_210/dStack_208`, `param_1[0x5b..0x5c]` from `local_200/1b8`, `param_1[0x70..0x73]` from `local_220/228/230/218`). Booleans go to `param_1+4`, `+0x41`, `+0x46`, `+99`.

**Fields r/w (Apple names):**
Reads of self ivars (`unaff_x20 + ...`):
- `MusicNowPlayingControlsViewController::currentLayoutType` (byte) — read
- `MusicNowPlayingControlsViewController::mode` (byte) — read
- `MusicNowPlayingControlsViewController::view` (via `objc_stub::view`) — read
- `MusicNowPlayingControlsViewController::___lazy_storage___titlesStackView` — read
- `MusicNowPlayingControlsViewController::reactionButton` — read
- `MusicNowPlayingControlsViewController::___lazy_storage___favoriteSystemButton` — read
- `MusicNowPlayingControlsViewController::___lazy_storage___contextSystemButton` — read
- `MusicNowPlayingControlsViewController::timeControl` — read (non-nil checked before every use)
- `MusicNowPlayingControlsViewController::volumeSlider` — read
- `MusicNowPlayingControlsViewController::routeSharePlayTogetherControl` — read
- `MusicNowPlayingControlsViewController::routeLabel` — read
- `MusicNowPlayingControlsViewController::playingItemAudioTraitButton` — read
- `MusicNowPlayingControlsViewController::shouldUseCollapsedModeInCompactExtended` (byte, compared to 1) — read
- `MusicNowPlayingControlsViewController::attributionView` — read
- `MusicNowPlayingControlsViewController::areControlsHidden` (byte, compared to 1) — read
- `MusicNowPlayingControlsViewController::artworkView` — read
- `MusicNowPlayingControlsViewController::deferArtworkModeUpdates` (byte) — read
- `MusicNowPlayingControlsViewController::nowPlayingShouldShowMotionBackground` (byte) — read
- `MusicNowPlayingControlsViewController::smartTransitionIndicatorView` — read
- `MusicNowPlayingControlsViewController::singIndicatorView` — read
- `MusicNowPlayingControlsViewController::splaweArtworkView` (decompiler spelling) — read

Reads of other Apple types:
- `_TtC5Music17PlayerTimeControl::slider`, `::elapsedTimeLabel`, `::liveLabel` (via `timeControl`) — read
- `_TtC5Music21NowPlayingContentView::isBeingDonated` (on `artworkView`), `::pauseArtworkUpdates` (global) — read

Writes: no direct stores to self ivars were seen. Writes happen through messages and to `param_1`: `setFrame:` on `splaweArtworkView`, setter-like calls on `timeControl` and `volumeSlider` (`FUN_10102e7a0`), and font assignments via vtable slots `0xe8` and `0x100` on the object returned by `FUN_1001b33e8(0)` and on `titlesStackView` (inferred: `UILabel`/`UIButton` font setters). `param_1[0..0x73]` is written at the end.

**Calls out:**
- ObjC message sends (objc_stub): `view`, `bounds`, `frame`, `traitCollection`, `displayScale`, `effectiveUserInterfaceLayoutDirection`, `sizeThatFits:`, `isHidden`, `superview`, `convertRect:toCoordinateSpace:`, `setFrame:`, `ascender`, `FUN_101014f40`, `FUN_10101a160`, `FUN_101020dc0`, `FUN_101025340`, `FUN_10102e6a0` (inferred: `+[UIFont systemFontOfSize:weight:]`, class `PTR__OBJC_CLASS___UIFont`), `FUN_10102e7a0` (inferred: a size/frame setter).
- UIKit class and symbol references: `UIFont`, `UIFontWeightSemibold`, `UIFontWeightRegular`, `UIView`, `UIControl`, `NSObject`.
- Swift / MusicCoreUI / MediaCoreUI: `CGRect.centeringAlong(_:in:)`, `centeringAlong(_:bounds:scale:)`, `applyingLayoutDirection(in:bounds:)`, `UIEdgeInsets.edges(_:inset:)`, `CGSize.uniform`, `UIView.safeAreaBarRegions`, `SliderView.Specs.barHeight`, `FeatureFlags.isEnabled(MusicUtilities.Feature)`, `Int.seconds`, `UIView.untransformedFrame`, `untransformedConvert(_:from:)`, `_CGRectGetMinX/MaxX/MinY/MaxY/Width/Height`.
- Array plumbing: `_$ss15ContiguousArrayV...` (make unique, reserve, append, endMutation), `_$ss18_CocoaArrayWrapper`, `_swift_allocObject`, `_swift_arrayDestroy`, `_swift_deallocClassInstance`.
- FUN_ addresses (unnamed Music.app functions): `FUN_100005760` (type metadata for the array), `FUN_100005e48` (ObjC class lookup, used with `UIView`, `UIControl`, `NSObject`), `FUN_1000288a0` (returns a value passed to the feature-flag check), `FUN_10003eb48` (called with `local_170` after the ascender call), `FUN_100046b80` (returns a rect-like value from bounds, applied several times), `FUN_1001a26c8` (called, result unused), `FUN_1001af068` and `FUN_1001af864` (array element getters), `FUN_1001b33e8` (returns an object that receives font setters), `FUN_10030893c` (returns object; flag at `+0x68` read with `beginAccess`), `FUN_1009a25ec` (array element getter for the Cocoa path), `FUN_10030514c` (once-initialiser for `DAT_10142f628/f630`).
- Swift runtime and ARC: `_swift_once`, `_swift_beginAccess`, `_swift_release_*`, `_swift_retain_*`, `_swift_setDeallocating`, `_objc_retain*`, `_objc_release*` (ignored per instructions).
- Traps: `SoftwareBreakpoint` calls at nil checks (addresses in the 0x1001a68xx–0x1001a6a00 range); these are not logic.

**Values (every UI constant in the code):**
- `600.0` — threshold, `600.0 < param_5` (line 309, flag `bVar1`); also `600.0 < dVar35` (line 882).
- `2.0` — ratio `param_4 / param_5 < 2.0` (line 310, flag `bVar13`); also `dVar91 / dVar35 < 2.0` (line 882).
- `800.0` — `dVar91 <= 800.0` (line 883).
- `34.0` — default spacing, bit pattern `0x4041000000000000` (line 392–393); replaced by `local_328` when `local_328*3 + 2*dVar34 <= dVar83`.
- `4.75` — divisor for the time-row vertical position (line 845).
- `30.0`, `40.0`, `40.0` — summed in the vertical offset (line 836).
- `0.5` — centring factor (lines 380, 381, 837, 1086).
- `-52.0` — constant added to the time-row x (line 1364).
- `0.0` — default for unused rects and gaps.
- Edge enum: `0xf` (all edges), `4` (bottom), `1` (top) passed to `UIEdgeInsets.edges(_:inset:)` (lines 275–276, 296). Inferred mapping: UIRectEdge top=1, left=2, bottom=4, right=8.
- Axis / anchor enum arguments to `centeringAlong`: `0`, `1`, `2`, `3` (lines 271, 404, 552, 802, 935 …). Meaning not confirmed; inferred horizontal/vertical/both.
- `currentLayoutType` (byte) cases: `0`, `1`, `2`, and `3+` (the `else`). `1` gets the main path; `0` and `2` get the shared tail.
- `mode` (byte) cases: `1` or `2` (`uVar23 - 1 < 2`), `2`, `3`, `4`, `< 5`, and a bit mask `0x19` (modes 0, 3, 4).
- UI layout direction: `IVar15 == 1` treated as right-to-left (inferred from UIKit's enum).
- Booleans: `shouldUseCollapsedModeInCompactExtended == 1`, `areControlsHidden == 1`, `nowPlayingShouldShowMotionBackground == 1`.
- Font: `param_6[0x11]` is the size (a runtime value, not a literal). Weights: `UIFontWeightSemibold` for the first font, `UIFontWeightRegular` for the second.
- Array setup: count `3` (`+0x10`), tag `7` (`+0x18`), storage `0x38` bytes.
- Bit constants: `0xc000000000000001` (native/Cocoa array tag), `0x3e` shift (Cocoa check).
- Colors, durations, springs, curves, alphas, scales, radii: none in this function.
- Insets / sizes: only the literal insets above; all other insets and sizes come from `param_6` slots at runtime.

**Unsure:**
- The method name is absent from the input. The class (`MusicNowPlayingControlsViewController`) is inferred from field symbols. Its role as the layout pass is inferred from the frame arithmetic.
- The meaning of `param_2` (16 bytes) and `param_3..5` is unclear. They are used as rect components in `CGRect*` helpers.
- `param_6` slot meanings are unnamed. Known uses only: `0x11` (font size), `0x1c`/`0x2f` (spacing), `0x10`, `0x14`, `0x20`, `0x21`, `0x2c`, and `0x1a`/`0x1b` (vertical thresholds). Others are not identified.
- The axis and edge enum numbering is inferred from UIKit conventions, not confirmed.
- What `FUN_10102e7a0(control, width)` does (setter vs. sizing) is not shown.
- `FUN_10030893c(0)` flag at `+0x68` is not identified (it selects between `liveLabel` and `elapsedTimeLabel`).
- The gate in step 14 (`FeatureFlags` key `MusicUtilities.Feature`) is not named beyond its symbol.
- Decompiler artifacts: line 521–524 uses `uRam0000000000000000` (unknown); line 1121 `_swift_once` call has extra arguments; line 535 `sizeThatFits_(0, dVar83)` has a nil receiver; line 1576 is an empty label; several `extraout_d0_*` values are register leftovers. Unreachable blocks were removed by Ghidra (`0x1001a3444`, `0x1001a32ec`).
- The exact order of the mode-1 / mode-2 branch at lines 1210–1256 and the `bVar26` / `bVar5` flags is hard to follow; the notes above follow the code's control flow, not a confirmed design.

## Summary

`FUN_1001a27a8` at `0x1001a27a8` is one long layout pass, inferred to belong to `MusicNowPlayingControlsViewController`. It reads `currentLayoutType` and `mode`, computes frames for the title stack, button row, time control, volume slider, route/SharePlay controls, attribution view, artwork, and indicators, then writes the results to an output array. Its only literal UI constants are 600, 800, 2.0, 34, 4.75, 30, 40, -52, 0.5, plus edge and axis enums. Fonts use `UIFontWeightSemibold` and `UIFontWeightRegular` at a runtime size from `param_6[0x11]`. Two `FeatureFlags` gates control artwork and splawe layout. No animation, spring, colour, alpha, or duration values appear in this function.
