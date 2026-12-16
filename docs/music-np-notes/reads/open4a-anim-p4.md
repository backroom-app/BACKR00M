# open4a anim-p4: Now Playing lyrics and queue panel animators

Source: `/home/user/ghidra-out/batches/open4a/anim-p4.c` (Ghidra decompile of Apple's iOS 27 Music.app, 11 functions, file order).
Conventions from the task: `unaff_x20` is Swift self (NowPlayingViewController, "NPVC"); `_TtC5Music...::name` are field offsets; `objc_stub::sel` are ObjC sends.
"Mode" below means the NPVC `mode` field at `_TtC5Music24NowPlayingViewController::mode` (a 4-word enum; the case tag is the top 2 bits of word 3).

Tag reading used throughout (inferred from the code, not from metadata):
- tag 1 (`0x4000000000000000` in word 3) = lyrics panel shown
- tag 0 (`0x0...`) = queue panel shown
- tag 2 (`0x8000000000000000`, rest zero) = nothing shown (idle sentinel)

---

## FUN_1006ad080 @ 0x1006ad080 (presentLyrics; level 1; called by FUN_1006b324c)

- **Does:** Presents the Lyrics panel over the Now Playing controls. Exits at once if mode is already the lyrics case. With Reduce Motion and the animate flag, it cross-fades the controls view instead. Otherwise it builds a lyrics VC, a `CustomMarginView` container, constraints, and the mode state, then runs an animated present or (when a present was already running) reverses it. Logs "presentLyrics reversing %{public}s" or "presentLyrics not reversing %{public}s".
- **Fields:**
  - `NowPlayingViewController::mode` (read; written with the new lyrics state at the end)
  - `playingItem` (nil check; metadata source)
  - `controlsViewController` (view, child-VC parent, backdropView, artwork frame)
  - `layoutType` (byte; drives margins, top offset, the 0x4010301 table, lyrics layout flag)
  - `animationData` (in-flight animator object: words 7–12 hold its state; closure array at +0x18)
  - `NowPlayingViewController::nowPlaying` (copied into the new lyrics VC)
  - `MusicNowPlayingControlsViewController::artworkTopOffset`, `artworkView`, `backdropView`, `mode` (byte, sets alpha)
  - `MusicNowPlayingLyricsViewController::delegate`, `syncedLyricsViewController`, `nowPlaying`, `layout`, `containerSize`, `artworkFrame`
  - `CustomMarginView::overrideLeadingMargin` (+ its bool at +8)
  - `presentLyricsTimer` (not touched here; see FUN_1006b2fd8)
- **Calls:**
  - Resolved: `_TtC5Music24NowPlayingViewController::...` fields; `FUN_1006c3838`, `FUN_1006c5678`, `FUN_1006c56b0`, `FUN_1006b26c0` (apply mode), `FUN_1001cf940` (release mode state), `FUN_1001b4fe0(uVar8, animated)`, `FUN_1001b4994`, `FUN_1006b9ed8(uVar8)`, `FUN_1006b5f64` (lyric-style check), `FUN_1002a7cf0` / `FUN_100008ed8` (NSUserDefaults key helpers), `FUN_1006b85bc` (builds the animator for the artwork-frame move), `FUN_1006c35bc` (animator set/reset), `FUN_10069fd10` (starts the animator), `FUN_10077eab4`, `FUN_100289448` (artwork frame update), `FUN_100296cc0`, `FUN_100281dd0`, `FUN_1002832e4`, `FUN_1002833fc`, `FUN_1006c04e4`, `FUN_1006c7bb4` / `FUN_1006c7bac` / `FUN_1006c38d4` / `FUN_1006c38a4` (closure thunks).
  - `MusicKit` library: `Library.shared`, `Library.isSupported` (SupportedStatus), `supportedStatus(for:action)` with `ShowLyricsAction`, `Song` legacy conversion.
  - ObjC: `UIAccessibilityIsReduceMotionEnabled`, `objc_stub::view`, `init`, `addChildViewController:`, `didMoveToParentViewController:`, `addSubview:`, `setAlpha:`, `setClipsToBounds:`, `setTranslatesAutoresizingMaskIntoConstraints:`, `activateConstraints:`, `constraintEqualToAnchor:` (bottom), `topAnchor` / `leadingAnchor` / `trailingAnchor` / `bottomAnchor`, `layoutIfNeeded`, `frame`, `convertRect:toCoordinateSpace:`, `innermostModelObject`, `metadataObject`, `isViewLoaded`, plus the unresolved stubs `FUN_101019820` (anchor constraint with constant), `FUN_10102f500` (animate, see Values), `FUN_10101f520` (insert below backdrop; inferred), `FUN_10102a5c0` (one-arg setter on the margin view; unsure), `FUN_101020dc0`, `FUN_10069a140` (stores constraint set with a closure; inferred).
  - `_CGRectGetHeight`, `_CGRectEqualToRect`.
  - `os_log` (`presentLyrics reversing` / `presentLyrics not reversing`).
- **Values:**
  - Reduce Motion path: animate duration `0x3fd3333333333333` = 0.3 s, options `0x500000`, a closure on the controls view (see Values notes below).
  - Mode tag test: `(word3 & 0xc000000000000000) == 0x4000000000000000` (already lyrics) exits; return value is `(word3 & 0xc000...) != 0x4000...`, i.e. false when lyrics was already shown.
  - Supported check: `uVar8 = 0x4010301 >> ((layoutType & 3) << 3)`: layout 0 → `0x01`, 1 → `0x03`, 2 → `0x01`, 3 → `0x04`. `uVar8 = 0` when the song is not supported.
  - Top constraint constant: `0x4050400000000000` = **80.0** when `layoutType == 1`, else **0.0**.
  - Leading/trailing margin `dVar50`: **8.0** when `layoutType >= 3`, else **0.0**.
  - `CustomMarginView::overrideLeadingMargin` = `0x4043000000000000` = **38.0** when `layoutType != 1`; the bool is `layoutType != 1`; else 0.0.
  - Controls alpha: **1.0** if the controls `mode` byte is nonzero, else **0.0**.
  - `setClipsToBounds` = **true** on the margin view.
  - Lyrics `layout` flag = `layoutType > 2`.
  - `LyricsOptionsManager.shared` option query with key **9** (value unnamed); when false and `FUN_1006b5f64` is false, a CoreAnimation filter name from `kCAFilterPlusL` is set (otherwise nil).
  - Container size: `(uVar51, param_4)` written to `containerSize`.
  - `artworkFrame` written from the converted artwork rect; compared with `CGRectEqualToRect`.
  - Animator branch: `FUN_1006b85bc(view, &local_110)` (artwork frame target); duration and curve are inside the helpers, not in this function.
- **Unsure:**
  - Exact meaning of `uVar8` (per-layout 1–4 byte table). Passed on to `FUN_1001b4fe0`, `FUN_1001b4994`, `FUN_1006b9ed8`. Probably a set of control-visibility bits. inferred.
  - The unresolved ObjC stub `FUN_10102f500` is called with `(UIView class, 0.3 as d0, view, 0x500000, block, nil)`. The argument layout matches `+transitionWithView:duration:options:animations:completion:`. inferred. See Values notes.
  - `LyricsOptionsManager` option 9 and the filter name are not resolved.
  - Whether the reversing branch (line 230–348) reads the animator state correctly from words 7–12 (`animationData +0x38..+0x68`). Layout and field names are guessed from offsets.
  - Which of the two `containerSize` words is the height (second word is `param_4`; first is an interim copy).
  - `FUN_10069a140(view, FUN_1006c3d8c)` (stores the top constraint set with a completion). inferred.
  - `FUN_1006c35bc` / `FUN_1006c5678` / `FUN_1006c56b0` purposes (mode retain/release/copy helpers, probably).

## FUN_1006b21cc @ 0x1006b21cc (level 1; called by FUN_1006c8000)

- **Does:** Runs a short UIView animation whose body is a closure wrapping `param_1`. Only the call is in this function; the closure is `thunk_FUN_1006c70e4`.
- **Fields:** none directly.
- **Calls:** `_swift_allocObject`, `__Block_copy`, `__Block_release`, `_swift_release_x22`, `_objc_opt_self`, `_objc_retain_x19`, `objc_stub::FUN_101016ca0` (unresolved ObjC send), `FUN_10005604c` (block invoke).
- **Values:**
  - Two doubles, both `0x3fd51eb851eb851f` = **0.33** (passed as d0 and d1, so the second is probably a delay or a second timing value).
  - Block flags: `0x42000000` (standard block descriptor).
- **Unsure:**
  - The selector behind `FUN_101016ca0` (probably `animateWithDuration:delay:options:animations:completion:`, but the second 0.33 could be something else). Unsure.
  - Options (none passed). Unsure.
  - Where this runs from (it is called from `FUN_1006c8000`, which is not in this file).

## FUN_1006b26c0 @ 0x1006b26c0 (level 0; called by FUN_1006b2d8c, FUN_1006b2fd8, FUN_1006ad080 and others)

- **Does:** Writes the current panel choice to user defaults (as an Int: 0 = nothing, 1 = queue, 2 = lyrics; twice when lyrics is shown or the layout is 3). Then, when the queue case applies, it applies a feature-flag path, and for the lyrics state it updates the lyrics background (composite renderer `isBehindLyrics`). Returns an animation-duration-ish double (`4.0`) or 0.
- **Fields:** `NowPlayingViewController::mode` (word 3 tag; payload byte-state at lyrics state +0x...), `layoutType`, `MusicNowPlayingLyricsViewController::state`, `MusicLyricsBackgroundView::renderer`.
- **Calls:** `FUN_100008ed8`, `FUN_1000288a0` (feature-flag lookup), `FUN_10029eff0`, `FUN_1002a7cf0` (defaults key), `FUN_10069dcec(4.0, 0)`, `FUN_10069e350`, `FUN_1006a1d30`, `FUN_10069ca20` (backdrop view), `__s12FeatureFlags...isEnabled`, `__sSo14NSUserDefaults...luis` (setter), `objc_stub::standardUserDefaults`, `_$s11MediaCoreUI8BackdropO17CompositeRendererC14isBehindLyricsSbvsTj`.
- **Values:**
  - `4.0` = `0x4010000000000000` passed to `FUN_10069dcec` when the tag is 1.
  - Defaults value: `uVar7` = 1 (tag 0), 2 (tag 1), 0 (tag 2).
  - Feature key `0xd` (13); the feature object is `__s14MusicUtilities7FeatureO0A0ON` (name not resolved).
  - Early-return sentinel: word 3 = `0x8000000000000000` with the other words zero.
- **Unsure:**
  - What `FUN_10069dcec(4.0, 0)` returns (used as the function's result when tag 1). Probably a duration or a scale. Unsure.
  - The meaning of the `isBehindLyrics` flag (probably whether lyrics sit over the backdrop). inferred.

## FUN_1006b2d8c @ 0x1006b2d8c (level 0)

- **Does:** Closes the queue panel. Re-applies the mode state, marks the queue button unselected, and clears the mode back to the idle sentinel. With the animate flag and tag 0 it also runs `FUN_1006b65b0` and `FUN_1006b6480` (layout / backdrop) first and `FUN_1006b74a0` at the end for the queue case.
- **Fields:** `NowPlayingViewController::mode` (read; zeroed to `{0,0,0,0x8000000000000000,0,0,0}` after the copy), `controlsViewController` (its `queueButton`).
- **Calls:** `FUN_1001cf898`, `FUN_1001cf940`, `FUN_1006b65b0`, `FUN_1006b6480`, `FUN_1006c5678`, `FUN_1006c56b0`, `FUN_1006b26c0`, `FUN_1001b4fe0`, `FUN_1001be738`, `FUN_1001bec88`, `FUN_1006b74a0`, `objc_stub::setSelected:` on `queueButton`.
- **Values:** Sentinel `0x8000000000000000` for word 3 (idle). `setSelected:0` on the queue button.
- **Unsure:** Exact name (queue close, probably `dismissQueue`). inferred. `FUN_1006b74a0` takes the old state and the animate flag; its body is not in this file.

## FUN_1006b2fd8 @ 0x1006b2fd8 (level 0)

- **Does:** Closes the lyrics panel. Invalidates `presentLyricsTimer` and nils it. Clears the mode to idle. When the layout is 3 and the mode is lyrics, it runs the fullscreen step first (`FUN_1006b6480`). Sets the lyrics button unselected. If the old mode was lyrics (tag 1), it dismisses through `FUN_1006b6a98`; otherwise it releases the old state.
- **Fields:** `presentLyricsTimer`, `NowPlayingViewController::mode`, `layoutType`, `controlsViewController` (its `lyricsButton`).
- **Calls:** `objc_stub::invalidate`, `FUN_1001cf898`, `FUN_1006b65b0`, `FUN_1006b6480`, `FUN_1006c5678`, `FUN_1006c56b0`, `FUN_1006b26c0`, `FUN_1001b4fe0`, `FUN_1001bf054`, `FUN_1006b6a98`, `FUN_1001cf940`, `objc_stub::setSelected:` on `lyricsButton`.
- **Values:** Sentinel `0x8000000000000000`; `setSelected:0`; `layoutType == 3` check for the extra step.
- **Unsure:** Whether `FUN_1006b6480`'s branch here is the fullscreen or the compact case (inferred from the layout 3 test). The `FUN_1006b6a98` call takes `(old mode words, animate flag)`.

## FUN_1006b324c @ 0x1006b324c (level 0; restores the saved panel)

- **Does:** Reads the saved panel choice from user defaults (via `FUN_1006b33fc`) and shows the matching panel. Choice 1 (queue): sets queue button selected, lyrics unselected, then `FUN_1006ab080(0,0)` (queue present, from another file). Choice 2 (lyrics): sets lyrics button selected, queue unselected, then `FUN_1006ad080(0)` (presentLyrics, not animated). Then writes the saved value back as `0`.
- **Fields:** `controlsViewController`, `queueButton`, `lyricsButton` (`MusicNowPlayingControlsViewController`).
- **Calls:** `FUN_1006b33fc`, `FUN_1001be738`, `FUN_1001bec88`, `FUN_1001bf054`, `FUN_1006ab080`, `FUN_1006ad080`, `FUN_1002a7cf0`, `FUN_100008ed8`, `__sSo14NSUserDefaults...luis` (setter), `objc_stub::standardUserDefaults`, `objc_stub::setSelected:`.
- **Values:** Writes `0` (Int) to the key after showing. Choices 1 and 2 as in FUN_1006b33fc.
- **Unsure:** Whether the key write to 0 is meant to clear a one-shot restore (probably: "shown once, do not show again on the next launch"). inferred.

## FUN_1006b33fc @ 0x1006b33fc (level 1; called by FUN_1006b324c)

- **Does:** Reads the saved panel Int from user defaults. Returns 0 (nothing), 1 (queue), or 2 (lyrics, also used for any other value and for a missing value after a fallback call).
- **Fields:** none (defaults key via `FUN_1002a7cf0`).
- **Calls:** `FUN_1002a7cf0`, `FUN_100008ed8`, `__sSo14NSUserDefaults...luig` (getter), `_swift_dynamicCast`, `FUN_1000f5e60` (nil fallback, unsure).
- **Values:** Getter default `1` (`local_48 = 1`). Return mapping: value 0 → 0, value 1 → 1, anything else → 2. Missing / cast failure → 2.
- **Unsure:** Whether the nil path (`FUN_1000f5e60`) is an assert or a real fallback. Unsure. The getter default of `1` is inferred as the key's default.

## FUN_1006b5f64 @ 0x1006b5f64 (level 1; called by FUN_1006b9ed8)

- **Does:** Returns true when the playing item is an `MPModelSong` that passes `FUN_10101cf80`, or when the trait collection's accessibility contrast is high (value 1). Used as a "use the alternate lyric look" flag.
- **Fields:** `playingItem` (of the NPVC; unaff_x20).
- **Calls:** `objc_stub::metadataObject`, `innermostModelObject`, `_swift_dynamicCastObjCClass(MPModelSong)`, `objc_stub::FUN_10101cf80` (song check), `objc_stub::traitCollection`, `objc_stub::accessibilityContrast`.
- **Values:** Accessibility contrast == 1 (high contrast).
- **Unsure:** Meaning of `FUN_10101cf80` (probably "song is explicit/clean" or "has lyrics"). Unsure.

## FUN_1006b6480 @ 0x1006b6480 (level 1; called by FUN_1006b2d8c, FUN_1006b2fd8)

- **Does:** Places a view (param_5) at a rect (param_2..param_4) and inserts it below the backdrop of the controls view, with constraints from `param_6`.
- **Fields:** `controlsViewController`, `backdropView` (controls).
- **Calls:** `objc_stub::frame`, `setTranslatesAutoresizingMaskIntoConstraints:`, `setFrame:`, `objc_stub::view`, `objc_stub::FUN_10101f520` (insert below backdrop; inferred), `FUN_100005e48` (NSLayoutConstraint class), `__sSa10FoundationE19_bridgeToObjectiveCSo7NSArrayCyF`, `objc_stub::FUN_10101a9c0` (constraints with array; inferred "activate" or "deactivate").
- **Values:** TranslatesAutoresizing = 1.
- **Unsure:** Whether `FUN_10101a9c0` activates or deactivates (the name suggests activate; the caller passes the constraints it just made). Unsure.

## FUN_1006b65b0 @ 0x1006b65b0 (level 1; called by FUN_1006b2d8c, FUN_1006b2fd8)

- **Does:** Updates the backdrop/motion background for the lyrics or queue step. Skipped when `FUN_100198444` says so (returns 0) or when `currentMotionData` is nil. Otherwise it reads the bounds and size class, then animates the backdrop: with `shouldShowMotionBackground` it runs a 0.35 s animate with options 4 and sets a width-dependent constant. Otherwise it runs a 0.2 s `animateWithDuration:animations:`.
- **Fields:** `controlsViewController`, `currentMotionData` (publisher: Combine `@Published`), `shouldShowMotionBackground`, `MusicNowPlayingControlsViewController::artworkView`, `backdropView`; `NowPlayingContentView::mode` (ushort), `containerView`.
- **Calls:** `FUN_100198444`, `FUN_10025ac18`, `FUN_100049454`, `FUN_100774000`, `FUN_100772bd4`, `FUN_100772d98`, `FUN_100039dfc`, `FUN_100039e50`, `__sSo17UITraitCollectionC5UIKitEy5Value...luig`, Combine keypath helpers, `objc_stub::animateWithDuration:animations:` (resolved), `FUN_1010175c0` (animate with duration/delay/options; unresolved), `objc_stub::setClipsToBounds:`, `objc_stub::bounds`, `objc_stub::horizontalSizeClass`, `objc_stub::traitCollection`, `objc_stub::FUN_10101b2e0`.
- **Values:**
  - `0x3fc999999999999a` = **0.2 s** (`animateWithDuration:animations:`, the non-motion branch).
  - `0x3fd6666666666666` = **0.35 s**, options **4**, delay / second argument **0**, completion nil (motion branch).
  - Width constant set in the closure (`dVar` from `uVar6`):
    - size class regular (`horizontalSizeClass == 2`) → **7.0** (`0x401c000000000000`)
    - size class compact → **5.5** (`0x4016000000000000`)
    - `NowPlayingContentView::mode` ushort: `>>14 == 0` uses the size class above; `>>14 == 1` with `(mode ^ 0xffff) & 0x101 == 0` checks a trait value (`FUN_100039dfc` / `FUN_100039e50`), otherwise **10.0** (`0x4024000000000000`); `>>14 == 2` is **10.0** only for `mode == 0x8000`; else **0.0**.
  - `setClipsToBounds:` = **1** on the containerView.
  - Block flag bytes: `0x42000000`.
- **Unsure:**
  - The exact value sets of the mode ushort (bit meanings).
  - Which option bit `4` is in the motion branch (4 = `UIViewAnimationOptionBeginFromCurrentState`, inferred from the enum value).
  - `FUN_1010175c0` selector and layout (the second argument is a plain `0` in an integer slot, so it is not a delay; unsure).
  - What `FUN_100198444` gates (probably "motion background disabled for this song"). inferred.

## FUN_1006b6a98 @ 0x1006b6a98 (level 1; called by FUN_1006b2fd8; the lyrics dismiss)

- **Does:** Dismisses the lyrics panel (logs "dismissLyrics reversing" or "dismissLyrics"). With Reduce Motion and the animate flag: a 0.3 s transition on the controls view (see Values notes). Otherwise: invalidates `lyricsFullScreenTimer`, then either (not animated) removes the lyrics view from its superview and parent VC, runs `FUN_1001b4508`, `FUN_1006a4ae4(1,1)`, `FUN_1006b3d28`, `FUN_100771464` (artwork restore when present), shows the backdrop lyric background (`FUN_10069ca20`, `setHidden:0`), and lays out; or (animated) builds the dismissing animator (`FUN_1006b8f0c`), sets its state, and starts it with `FUN_10069fd10`. A reversing dismiss re-uses the in-flight `animationData` state.
- **Fields:** `lyricsFullScreenTimer`, `animationData`, `controlsViewController` (view, `artworkView`, `backdropView`), `NowPlayingViewController::layoutType` (not read here).
- **Calls:** `FUN_100005f84` (logger), `__s2os6LoggerV...`, `__os_log_impl`, `objc_stub::FUN_10102f500` (transition, see Values), `objc_stub::invalidate`, `objc_stub::removeFromSuperview`, `objc_stub::removeFromParentViewController`, `objc_stub::setHidden:`, `objc_stub::layoutIfNeeded`, `objc_stub::view`, `FUN_1001b4508`, `FUN_1006a4ae4`, `FUN_1006b3d28`, `FUN_100771464`, `FUN_10069ca20`, `FUN_1006b8f0c`, `FUN_1006c35bc`, `FUN_1006c35b0` / `thunk_FUN_10024bdc4` / `thunk_FUN_10024bd98` (completion closures), `FUN_10077eab4`, `FUN_10069fd10`, `_UIAccessibilityIsReduceMotionEnabled`.
- **Values:**
  - `0x3fd3333333333333` = **0.3 s** (reduce motion), options `0x500000`, block `FUN_1006c38a4`, view = controls view.
  - `FUN_1006a4ae4(1,1)`, `FUN_1006a4ae4` args are flags 1,1.
  - Logger type `0x8220102`-style format is `%{public}s` (presentLyrics) and a 2-byte empty string here.
- **Unsure:**
  - Whether the non-animated path (`removeFromSuperview` + `removeFromParentViewController` and `FUN_1001b4508`) is the final teardown or an early path. Unsure.
  - The animated path's timing (inside `FUN_1006b8f0c` / `FUN_10069fd10`, not in this file). Unsure.
  - The meaning of `FUN_1006a4ae4(1,1)`. Unsure.

---

## Summary

Animations found in this file (all in the Now Playing lyrics / queue panel; the queue's own present is `FUN_1006ab080`, outside this file):

1. **Lyrics present (FUN_1006ad080).** The lyrics container (`CustomMarginView` wrapping the lyrics VC's view) is inserted below the controls backdrop and pinned to the controls view with four constraints. Top: `layoutType == 1` → 80 pt, else 0 pt. Leading/trailing: ±8 pt when `layoutType >= 3`, else 0. `overrideLeadingMargin`: 38 pt when `layoutType != 1`. The controls alpha goes to 1.0 or 0.0 by the controls `mode` byte. The present is animated through an animator (FUN_1006b85bc / FUN_10069fd10; timing not in this file). With Reduce Motion it is a 0.3 s cross-dissolve transition of the controls view instead. A present in progress (the dismiss animator) is reversed mid-flight by reading the in-flight state from `animationData`.
2. **Lyrics dismiss (FUN_1006b6a98).** Reduce Motion: a 0.3 s cross-dissolve transition of the controls view. Normal: an animator built by FUN_1006b8f0c, started with FUN_10069fd10 (timing not in this file), or a direct teardown with no animation. Reversal is supported the same way.
3. **Backdrop/motion background (FUN_1006b65b0).** When the lyrics or queue step changes, a motion background animates: 0.35 s with options 4 (BeginFromCurrentState) when `shouldShowMotionBackground` is set, else 0.2 s `animateWithDuration:animations:`. The constant set inside the animation is 7.0 / 5.5 / 10.0 / 0.0, chosen by size class and the mode ushort.
4. **Short 0.33 s animation (FUN_1006b21cc).** Unnamed closure animation, 0.33 s, probably run from `FUN_1006c8000`. Purpose not confirmed in this file.
5. **Panel swap and restore (FUN_1006b2d8c, FUN_1006b2fd8, FUN_1006b324c).** Queue close, lyrics close, and restore on launch. Button selection flips (`queueButton` / `lyricsButton`), the mode goes to the idle sentinel, and the panel choice is saved to defaults (0 none / 1 queue / 2 lyrics).

Values to keep in mind: 0.2 s, 0.3 s, 0.33 s, 0.35 s; top 80 and 0; margins 8 and 0; leading override 38; width constants 5.5, 7, 10; defaults 0/1/2; the mode-tag 1 is lyrics (inferred).

Most important addresses:
- `0x1006ad080`: presentLyrics (container, constraints, animator, reversal).
- `0x1006b6a98`: dismissLyrics (0.3 s cross-dissolve on reduce motion; animator otherwise).
- `0x1006b65b0`: motion backdrop animation (0.35 s with options 4; 0.2 s else; 7.0 / 5.5 / 10.0 constants).
- `0x1006b324c`: restore the saved panel on launch (queue `FUN_1006ab080` or lyrics `FUN_1006ad080`).
- `0x1006b26c0`: applies the mode to defaults and the lyrics background.
- `0x1006b2d8c` / `0x1006b2fd8`: queue and lyrics panel close.
- `0x1006b21cc`: 0.33 s closure animation (purpose unconfirmed).
- `0x1006b33fc`: reads the saved panel choice (0 / 1 / 2, default 1).
- `0x1006b6480`: frame and constraints helper, inserts a view below the backdrop.
- `0x1006b5f64`: high-contrast / song check that picks the lyric look.

Inferred items (summary): the mode tag meanings (0 queue, 1 lyrics, 2 idle); the transition option `0x500000` as `UIViewAnimationOptionTransitionCrossDissolve` (5 << 20); option `4` as `BeginFromCurrentState`; the selector behind `FUN_10102f500` as `transitionWithView:duration:options:animations:completion:`; the meaning of `uVar8` and the 0x4010301 table; the `LyricsOptionsManager` option 9 and the `kCAFilterPlusL` filter; the meaning of the 0.33 s closure animation.
