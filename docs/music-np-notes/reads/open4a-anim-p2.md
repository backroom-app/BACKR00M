# open4a anim-p2: read of /home/user/ghidra-out/batches/open4a/anim-p2.c

Scope: all 2093 lines, 22 functions, file order. Naming used in the file: `unaff_x20` is Swift self; `_TtC5Music...::name` are field names; `objc_stub::sel` are ObjC sends.

Headline: this file has no Queue or Lyrics open/close animator. It has no `animate` blocks, no spring mass/stiffness/damping, no durations, no curves and no option flags. The animation-adjacent code is listed in the Summary. Everything below is what the decompile shows.

---

## FUN_1001bec88 @ 0x1001bec88

- Does: refreshes the controls' shuffle, repeat and queue buttons. If the layout flag from `FUN_10069c590(currentLayoutType)` is clear, it hides shuffle and repeat. If set and `nowPlaying` and its `tracklist` exist, it copies the tracklist's shuffle type and repeat type into the buttons' stored fields, updates each button's visibility from whether its command exists, then sets the queue button's tint and background from its selected state and a trait-collection bool.
- Fields: `MusicNowPlayingControlsViewController::currentLayoutType`, `shuffleButton`, `repeatButton`, `nowPlaying`, `queueButton`; `_TtC5Music23NowPlayingShuffleButton::shuffleType`; `_TtC5Music22NowPlayingRepeatButton::repeatType`.
- Calls: `FUN_10069c590`, `FUN_10003a688` (trait collection), a UITraitCollection subscript, `FUN_10003a02c`, `FUN_10003a3b8` (called when a type changes), `Tint.normal` getter (`UIColor.MusicCoreUI.Tint.normal`), `_swift_once`. ObjC: `setHidden:`, `tracklist`, `shuffleType`, `repeatType`, `shuffleCommand`, `repeatCommand`, `isSelected`, `setTintColor:`, `setBackgroundColor:`, `systemBackgroundColor`, `blackColor`, `clearColor`, `traitCollection`.
- Values: none numeric. Layout test is bit 0 of the layout byte. Colours: when the trait bool is clear and the queue button is not selected, tint is `Tint.normal(0)` and background is `clearColor`. When selected, tint is `systemBackgroundColor`, background is `Tint.normal(0)`. In the trait-set branch: not selected gives tint from lazy global `DAT_10143a550` (init `FUN_1005c45b8`) and background `blackColor`; selected gives tint `blackColor` and background the same lazy global.
- Unsure: what `FUN_10069c590` tests; which trait key the subscript reads; the resolved colour of `DAT_10143a550`. No animation in this function; changes apply immediately.

## FUN_1001bf054 @ 0x1001bf054

- Does: `updateLyricsButton`. Sets a transform on the lyrics button and then sets its enabled state and colours.
  - Transform: `CGAffineTransformMakeTranslation(0, ty)`, with `ty = 1.0` when the lyrics button is selected and `0` otherwise, applied with `setTransform:`.
  - Availability: `uVar15` is 1 when the playing item's `MPCPlayerResponseItem.supportsLyrics` is true. Otherwise it comes from `FUN_101030220` on the tracklist, then `FUN_10101f7c0`, or 0.
  - If the button is not selected and lyrics are not available: tint from `FUN_101023d00(UIColor)` or lazy global `DAT_10143a510` (init `FUN_1005c44a8`), background `clearColor` or `blackColor`, `setEnabled:0`, then a log line that says "disabling lyrics button".
  - Otherwise: `setEnabled:1`, tint `Tint.normal` / `systemBackgroundColor` (or `blackColor` / lazy global `DAT_10143a550`), background `clearColor` / `Tint.normal(0)` (or `blackColor` / lazy global), then a log line that says "enabling lyrics button".
- Fields: `MusicNowPlayingControlsViewController::lyricsButton`; `_TtC5Music...` not used; `ICEnvironmentMonitor` shared monitor (`FUN_1010203a0` reads `isRemoteServerLikelyReachable`).
- Calls: `FUN_10069c590` not used here; `FUN_10003a688`, a UITraitCollection subscript, `FUN_101030220`, `FUN_10101f7c0`, `FUN_1005c44a8` / `FUN_1005c45b8` (lazy colour inits), `FUN_101023d00`, `_CGAffineTransformMakeTranslation`, `_swift_once`, `os_log`. ObjC: `isSelected`, `setTransform:`, `setTintColor:`, `setBackgroundColor:`, `setEnabled:`, `playingItem`, `tracklist`, `sharedMonitor`, `systemBackgroundColor`, `blackColor`, `clearColor`.
- Values: translation `ty = 1.0` (bit pattern `0x3ff0000000000000`) when selected, else `0`; `tx = 0`. Log format string `"...updateLyricsButton disabling lyrics button isRemoteServerLikelyReachable=%{bool,public}d"` and the enabling twin. No durations, no springs.
- Unsure: whether the translation is in points (inferred: yes, it is a CGAffineTransform); a 1 pt nudge is unusual, so check the decompile of the `ty` argument (the third register may be stray). The transform is set immediately, with no animation block in this function. The function name is `FUN_1001bf054` but the log text says `updateLyricsButton`; the name came from the string.

## FUN_1001cf898 @ 0x1001cf898

- Does: retain helper (outlined copy) for a two-word Swift value whose tag is the top two bits of `param_4`. Tag 1: retain `param_3`. Tag 0: retain `param_6` as a bridge object, take `param_7` as `param_3`, then retain `param_3`. Other tags: return.
- Fields: none.
- Calls: `_swift_bridgeObjectRetain`, `_objc_retain` variants.
- Values: tag shift `>> 0x3e`.
- Unsure: the exact enum; callers are `FUN_10069dcec`, `FUN_10069f...` (see `FUN_1001cf940` for release), `FUN_10025ac18`, `FUN_1006c35bc`, `FUN_1006b...`. Not animation.

## FUN_1001cf940 @ 0x1001cf940

- Does: release counterpart of `FUN_1001cf898`, same tag logic with `_swift_bridgeObjectRelease`.
- Fields, calls, values: as above.
- Unsure: as above. Not animation.

## FUN_10023f58c @ 0x10023f58c

- Does: returns the fixed value `0x1013f5ca8` (a 16-byte return via `ZEXT816`). Probably a static metadata or singleton accessor.
- Calls: `_objc_opt_self`.
- Values: constant `0x1013f5ca8`.
- Unsure: identity of the object. Not animation.

## FUN_10025ac18 @ 0x10025ac18

- Does: decides whether editorial motion artwork (a "flavour") fits an aspect ratio. Ratio = `param_2 / param_1`; inferred: `param_1` is width and `param_2` is height.
  - If ratio <= 1.75: if `param_2 <= 1000`, reject when ratio < 1.4; otherwise reject when ratio < 1.3. Then use the square motion detail.
  - If ratio > 2.2: reject.
  - Otherwise (1.75 < ratio <= 2.2): use the tall motion detail.
  - Then it compares flavour values (`==` from `MusicKitInternal`), tries the tall detail if the square one fails, and returns a bool from a Combine `@Published` value read through key paths `DAT_1010fc270` and `DAT_1010fc298`.
- Fields: `EditorialVideoArtworkFlavor` metadata and value witness; `Combine.Published` storage.
- Calls: `FUN_100049454`, `FUN_10025e39c`, `motionDetailTall`/`motionDetailSquare` getters, `_swift_getKeyPath`, `_$sSQ2eeoiySbx_xtFZTj` (`==`), `_swift_release_x22/x23`.
- Values: thresholds `1.75`, `1.4`, `1.3`, `2.2`, `1000.0`.
- Unsure: the final bool's meaning (the published value and its case 1 test); whether `param_1` really is width. Not an open/close animator; this is artwork eligibility.

## FUN_10029eff0 @ 0x10029eff0

- Does: if `param_2 == 0`, calls `_swift_errorRetain(param_1)`; otherwise returns.
- Values: none.
- Unsure: which error-carrying value it retains. Not animation.

## FUN_1002d39d4 @ 0x1002d39d4

- Does: stores a player response in the Queue view controller. If the view is not loaded, it writes `_playerResponse`. If loaded, it copies a Swift block that captures self and the response, writes it into `updateContext` under `_swift_beginAccess`, and dispatches the block asynchronously (QoS unspecified, group 0). Dispatch receiver not resolved.
- Fields: `_TtC5Music29NowPlayingQueueViewController::updateContext`, `::_playerResponse`.
- Calls: `FUN_1002fa868`, `objc_stub::isViewLoaded`, `_swift_allocObject`, `__Block_copy`, `__Block_release`, `dispatch_async` (via `OS_dispatch_queue.async(group:qos:flags:execute:)`), `_swift_beginAccess`.
- Values: block descriptor flags `0x42000000`; no timings.
- Unsure: the queue that receives the dispatch. Not animation.

## FUN_1002fa454 @ 0x1002fa454

- Does: forwards `param_1` to `FUN_1000057d4` with a class descriptor (`TargetClassDescriptor_101186978`).
- Values: none.
- Unsure: what `FUN_1000057d4` does (probably a cast or class check). Not animation.

## FUN_1002fbd64 @ 0x1002fbd64

- Does: builds an `MPModelPlaylist` for the device library. It takes `MPModelPlaylist.defaultKind`, `MPMediaLibrary.device` and its `persistentID` (nil leads to a trap), makes an `MPIdentifierSet(kind:deviceLibraryPID:)`, allocates an `MPModelPlaylist` with that set and a block (`FUN_1002bea88`), and returns it.
- Calls: `FUN_100005e48`, `FUN_1002fbe...` family, `objc_stub::FUN_10101e4a0`, `FUN_101023000`, `persistentID`, `_swift_isEscapingClosureAtFileLocation`.
- Values: block flags `0x42000000`.
- Unsure: which Queue screen uses this playlist. Not animation.

## FUN_100304bec @ 0x100304bec

- Does: gets a set of scenes (`UIScene` class) from `objc_stub::FUN_1010196e0(self)`, bridges it to a Swift array, then scans for the first element whose byte at `+0x10` equals `param_1`. It returns that element and its second word, or 0 when none matches.
- Calls: `FUN_100005e48`, `FUN_1002c0200`, `FUN_1003041c0`, `_$sSh...` bridging, `_swift_unknownObjectRetain`, `_swift_bridgeObjectRelease`.
- Values: element stride 0x10; match on byte `param_1`.
- Unsure: what the match value means (a scene or role enum). Not animation.

## FUN_10030655c @ 0x10030655c

- Does: the scrubber drag handler on `PlayerTimeControl`. Inputs: `param_1` a fraction (double, d0), `param_2` the tracking flag (byte), `param_3` the control.
  1. Reads the time model with `FUN_10030893c`. Duration is `model+0x50` unless the state byte `model+0x68` is 2, in which case it is 0. Seconds = fraction × duration.
  2. Calls `timeDidChangeHandler(seconds, tracking)` if set. Then `FUN_1003080bc(seconds, duration - seconds)`.
  3. If the tracking flag changed: store `_tracking`, call `layoutIfNeeded` on the slider view (`FUN_100307f9c`). Tracking on: `setTransform:` with `SliderView.Specs.expandedTransform` (an accessor). Tracking off: `setTransform:` with the identity. Then calls `scrubbingDidChangeHandler(tracking)`.
  4. VoiceOver: if not tracking or VoiceOver is off, reset `lastScrubbedSecond` to 0 with its flag set. Otherwise, when the second changed, store it and yield a string to the `scrubAnnouncementContinuation` async stream.
- Fields: `PlayerTimeControl::timeDidChangeHandler`, `scrubbingDidChangeHandler`, `_tracking`, `lastScrubbedSecond`, `scrubAnnouncementContinuation`; time model at `+0x38`, duration `+0x50`, state `+0x68`.
- Calls: `FUN_100005760`, `FUN_10002d600`, `FUN_100033874`, `FUN_1000f5e60`, `FUN_100307f9c`, `FUN_1003080bc`, `FUN_10030893c`, `FUN_10030a618`, `SliderView.Specs.expandedTransform` getter, `_swift_beginAccess`, `_swift_unknownObjectWeakLoadStrong`, `_UIAccessibilityIsVoiceOverRunning`, `layoutIfNeeded`, `setTransform:`.
- Values: identity transform a = 1.0 (`0x3ff0000000000000`), d = 1.0, others 0. Range guards: `0x7fefffffffffffff` (greatest finite double), `-9.223372036854778e+18` and `9.223372036854776e+18` (Int64 bounds). Returns 0.
- Unsure: the `expandedTransform` values (not in this file); what `FUN_1003080bc` updates (inferred: remaining-time text). The transform is set immediately with no animation block here, so any animation must come from the caller or the slider. Not an open/close animator.

## FUN_1003569b4 @ 0x1003569b4

- Does: generic Swift `Task` creator. It reads the executor and priority, sets flags (base `0xc00`, `| 0x1000` when not on the current executor, `| 0x10000` for create), and calls `swift_task_create`. With a name string, it first makes a UTF-8 C string copy. If already on the executor, it runs the task immediately (`swift_task_immediate`).
- Values: flags `0xc00`, `0x1000`, `0x10000`; task context kinds 6 and 7.
- Unsure: which caller and which closure. Not animation.

## FUN_1004515e4 @ 0x1004515e4

- Does: creates a serial dispatch queue labelled `"indexPath response "`, with QoS unspecified, inherited autorelease frequency and a target, and stores it in `*param_1` with a flag byte at `+8` cleared. It also reads two offsets from `FUN_100454ba8` and makes an empty array.
- Calls: `FUN_100005760`, `FUN_100005e48`, `FUN_100027454`, `FUN_1000efde4`, `FUN_100454ba8`, `FUN_100454fa4`, `OS_dispatch_queue.init(label:qos:attributes:autoreleaseFrequency:target:)`.
- Values: label as a Swift small string (length tag `0xd00000000000002d`); inherit frequency `0x...`.
- Unsure: which index-path feature owns it. Not animation.

## FUN_1005c42fc @ 0x1005c42fc

- Does: fills the global Now Playing layout-metrics table `DAT_1014d2e40` (416 bytes, 52 doubles) by calling `FUN_1005c4cb4` with `UIEdgeInsetsZero` (top, left, bottom, right, all 0 inferred), layout kind 0, `SafeAreaBarRegions.none`, and the current trait collection, then `memcpy`.
- Fields: `UIView.MusicCoreUI.SafeAreaBarRegions.none`.
- Calls: `FUN_1005c4cb4`, `_memcpy`, `objc_stub::currentTraitCollection`, `_swift_bridgeObjectRetain`.
- Values: table size `0x1a0` bytes (52 doubles).
- Unsure: when this is called (no callers listed). Not animation.

## FUN_1005c4cb4 @ 0x1005c4cb4

- Does: fills 52 doubles of layout metrics for Now Playing. Inputs: `param_5` (top inset, 0 at the only call site), `param_6` (left), `param_7` (bottom), `param_8` (right), `param_9`, `param_10` (layout kind byte: 0, 1, 2 or 3+), `param_11` (safe-area regions), `param_12` (trait collection). Also used: headline and subheadline preferred fonts at ExtraExtraExtraLarge (`objc_stub::FUN_101015860`), accessibility text-size bool from `preferredContentSizeCategory`, and `CGRectGetMinY/MaxY` of the safe-area top and bottom.
- Numbers `seconds(n)` are `Int.MusicUtilities.seconds` calls with literal arguments (listed below as `s(n)`). Name suggests a duration but they are used as layout values; treat as unsure.

Output table (index = double index; byte offset = index × 8). `kind` is `param_10`.

| idx | value |
|---|---|
| 0 | max(8, safe-top minY) |
| 1 | kind 0 / 2 / 3+: max(table[kind] at `DAT_10110d660`, param_7); kind 1: param_7 + 14 (38 if param_7 <= 0) |
| 2 | max(8, rect maxY - safe-bottom maxY) |
| 3 | kind 0: max(32, param_9); kind 1: param_9 + 14 if param_9 > 0 else 38; kind 2: max(78, param_9); kind 3+: max(52, param_9) |
| 4, 6, 8, 10 | 0 |
| 5, 7 | 24 |
| 9, 11 | 12 |
| 12..16 | s(24), s(38), s(266), s(72), s(230) |
| 17 | accessibility text size ? 33 : 20 |
| 18 | 60 |
| 19 | 4 |
| 20, 21 | 32 |
| 22 | 20 |
| 23 | 2 |
| 24, 25 | 32 |
| 26 | kind 0 / 2: 200; kind 1 / 3+: 140 |
| 27 | kind 0: 110; kind 1: 95; kind 2: 130; kind 3+: 110 |
| 28 | accessibility ? 50 : local170 (kind 0: 32 if param_5 <= 754 else 40; kind 1/2/3+: 40) |
| 29, 30, 31 | s(8), s(2), s(4) |
| 32 | kind 0: 13; kind 1: 12; kind 2 / 3+: 14 |
| 33 | s(48) |
| 34 | 9 |
| 35 | s(41) |
| 36 | kind 0 / 1: 2 if param_8 == 0 else 6; kind 2 / 3+: 6 |
| 37 | 17 |
| 38 | s(35) |
| 39 | kind 0: 36; kind 1: 86; kind 2: 50; kind 3+: 32 |
| 40 | kind 0: 12 if param_6 <= 20 else 7; kind 1: 7; kind 2 / 3+: 12 |
| 41 | kind 0: 22; kind 1: 23; kind 2: 36; kind 3+: 16 |
| 42 | s(44) |
| 43 | s(10) |
| 44, 48, 49 | s(16) |
| 45 | kind 0 / 1 / 2: 32; kind 3+: 25 |
| 46 | s(4) |
| 47 | s(66) |
| 50 | headline preferred font metric (`FUN_101015860`, inferred: size or line height) |
| 51 | subheadline preferred font metric (same) |

Other values: none the table depends on beyond these. The table is not animated.

- Calls: `_$sSi14MusicUtilitiesE7secondsSdvg`, `_$sSo21UIContentSizeCategory...isAccessibilityCategory`, `SafeAreaBarRegions.top/bottom`, `_CGRectGetMinY`, `_CGRectGetMaxY`, `objc_stub::preferredContentSizeCategory`, `objc_stub::FUN_101015860`, `_objc_opt_self`, `_objc_release_x20/x26`.
- Unsure: the table `DAT_10110d660` contents (not in this file); the meaning of `param_10` kinds (inferred: Now Playing layout sizes); the names of the 52 slots; whether `s(n)` is a point scale. Not an animation.

## FUN_100603df4 @ 0x100603df4

- Does: if the byte `(w3 >> 8) & 0xff` is below 0xff, calls `FUN_10034d1b0`. Otherwise returns.
- Values: 0xff.
- Unsure: input register and what `FUN_10034d1b0` does. Not animation.

## FUN_10069a140 @ 0x10069a140

- Does: an array append-contents helper. It reads the element counts of two arrays (or a Cocoa wrapper), reserves the combined count with `FUN_10002164c`, calls the closure `param_2` to initialise the new elements, then updates the count. Traps on overflow.
- Calls: `FUN_10002164c`, `__ss18_CocoaArrayWrapperV8endIndex`, `_swift_bridgeObjectRelease`.
- Values: none.
- Unsure: the caller. Not animation.

## FUN_10069ca20 @ 0x10069ca20

- Does: lazy getter for `NowPlayingViewController.animatedBackgroundView`. If the stored view is nil, it creates a UIView for autolayout (`objc_allocWithZone`, `init`) and stores it. It returns the old stored value. The callers (`FUN_10069f494`, `FUN_10069dcec`) use the result as the backdrop view for `MusicLyricsBackgroundView::isPaused` and `metalView`.
- Fields: `NowPlayingViewController::___lazy_storage___animatedBackgroundView`.
- Calls: `FUN_10043f8a8`, `_swift_getObjCClassFromMetadata`, `_objc_allocWithZone`, `objc_stub::init`, `UIView.MusicUtilities.forAutolayout`.
- Values: none.
- Unsure: the return value on the create path is set to 0 in this decompile. A caller then dereferences it, which would crash, so this may be a decompile artifact or a real bug; check the disassembly. Not an animation, but it is the backdrop view that the pause/resume code below drives.

## FUN_10069dcec @ 0x10069dcec

- Does: decides whether to schedule the full-screen lyrics timer (`lyricsFullScreenTimer`). It returns early with `param_2` (passthrough) when:
  - layout type is 3;
  - the lyrics state (mode case 1, synced lyrics VC method at `+0x140`) reports true (then returns 0);
  - a timer already exists, the controls VC is nil, a route picker or SharePlay sheet is up, or mode is not case 1.
  - Otherwise, with `state` tag 1 and value 2, or no `nowPlaying` (or `FUN_101022e80` true), it skips the timer. Else it reads a user setting via `standardUserDefaults` and `FUN_1006bb160`. If that is false and `shouldIgnoreFullscreenTimer` is false, it creates a non-repeating `NSTimer` (`FUN_101025440`) with interval `param_1` (the caller's value), a weak-self block (`FUN_1006c5860` / `FUN_100329d28`), and stores it in `lyricsFullScreenTimer`, then returns 0.
- Fields: `NowPlayingViewController::layoutType`, `mode`, `lyricsFullScreenTimer`, `controlsViewController`, `shouldIgnoreFullscreenTimer`, `nowPlaying`; `MusicNowPlayingLyricsViewController::state`, `syncedLyricsViewController`; `MusicNowPlayingControlsViewController::isPresentingRoutePicker`, `isPresentingSharePlayTogetherSessionManagement`.
- Calls: `FUN_1001cf898`, `FUN_10029eff0`, `FUN_1006bb160`, `FUN_101022e80`, `FUN_101025440`, `FUN_1006c5860`, `FUN_100329d28`, `_swift_allocObject`, `_swift_unknownObjectWeakInit`, `__Block_copy`, `__Block_release`, `_swift_release_x8`, `objc_stub::standardUserDefaults`, `_swift_bridgeObjectRelease`.
- Values: timer repeats = 0 (false). Interval = `param_1` (not a literal here). Layout type 3 and mode case 1 are the tests.
- Unsure: the timer's interval and the defaults key (both come from callers or other files). Inferred: this is the delay before lyrics switch to full screen. Not an open or close animator itself.

## FUN_10069e350 @ 0x10069e350

- Does: sets `UIApplication.idleTimerDisabled`. Value = (`nowPlaying` state == 2 and mode is case 1). It logs `"[NowPlayingViewController] idleTimerDisabled = %s"` with `yes` or `no`.
- Fields: `NowPlayingViewController::nowPlaying`, `mode`.
- Calls: `objc_stub::state`, `objc_stub::sharedApplication`, `objc_stub::FUN_1010287e0` (sets idle timer), `os_log`, `FUN_100012840` (string from Bool), `_swift_slowAlloc/Dealloc`.
- Values: state 2; mode case 1; log format string.
- Unsure: what state 2 and mode case 1 mean (inferred: playing, and lyrics-style mode). Not animation.

## FUN_10069f494 @ 0x10069f494

- Does: pauses or resumes the backdrop animation (the Metal view in `MusicLyricsBackgroundView`), with `param_1` a flag (bit 0 checked; meaning unsure).
  1. If the view's window scene's `activationState == 2` (UIScene background), pause the backdrop ("scene is not foreground").
  2. Else, if the controls VC is nil, trap. Then, if the morphing motion artwork state is not showing or `splaweArtworkView` content is nil, follow the pause path ("showing motion art") when `param_1` bit 0 is clear.
  3. Else, get the tracklist's item (`FUN_101030220`) and the shared `ICEnvironmentMonitor` (`FUN_10101a780`). Thermal check: `level < 0x14` is evaluated with `uVar8`. Pause is set to `isTrulyActive(vocals control)` only when `uVar8 == 0` and an item exists.
  4. Sets `isPaused` on the backdrop and `metalView` via `FUN_101029e40` / `FUN_101027e40`, and logs "Resuming backdrop animation" or "Pausing backdrop animation: vocals are active or thermal pressure is high".
- Fields: `MusicLyricsBackgroundView::isPaused`, `metalView`; `MorphingMotionArtworkContainer::state`; `MorphingMotionArtworkState::__observationRegistrar`; `NowPlayingArtworkView::content`; `MusicNowPlayingControlsViewController::splaweArtworkView` (name as in the decompile); `NowPlayingViewController::view`, `controlsViewController`, `morphingMotionArtworkContainer`, `nowPlaying`.
- Calls: `FUN_10069ca20`, `FUN_100198444`, `FUN_1006a0e1c`, `FUN_1006c55bc`, `FUN_1006c1378`, `_$s11Observation...access`, `objc_stub::window/windowScene/activationState/view`, `objc_stub::FUN_10101a780`, `objc_stub::FUN_101030220`, `objc_stub::FUN_101029e40`, `objc_stub::FUN_101027e40`, `_$sSo23MPCVocalsControlCommandP...isTrulyActive`, `ICEnvironmentMonitorThermalPressureLevel.<`, `os_log`, `_swift_getKeyPath`.
- Values: `activationState == 2` (UIScene background); thermal threshold `0x14` (20); log strings. No durations or springs.
- Unsure: the thermal comparison direction and the log message disagree (the message says "thermal pressure is high", but the code pauses only when `uVar8 == 0`, which reads as "not below 20"; check the operator). The meaning of `param_1`. The flag and its parameter type. Not an open or close animator: it pauses an always-on backdrop.

---

## Summary

Animations in this file (none is an open or close animator):

1. Lyrics button nudge (`FUN_1001bf054`, 0x1001bf054): when the lyrics button is selected, a translation of ty = 1.0 (inferred points) is applied with `setTransform:`; otherwise ty = 0. The set is instant; no animation block, duration or spring here. Unsure about the 1 pt value.
2. Scrubber expand (`FUN_10030655c`, 0x10030655c): on drag begin, the slider view gets `SliderView.Specs.expandedTransform` (values defined elsewhere); on drag end, identity. Instant here; no spring or duration in this file.
3. Backdrop pause and resume (`FUN_10069f494`, 0x10069f494): the lyrics backdrop Metal view pauses when the scene is backgrounded, when the motion artwork is showing, or when vocals are active with thermal pressure (threshold 20); it resumes otherwise. No timing.
4. Lyrics full-screen timer (`FUN_10069dcec`, 0x10069dcec): a non-repeating NSTimer, interval from the caller, started only in lyrics mode when no timer exists and the controls are not presenting a sheet. Inferred: this delays the full-screen lyrics switch.
5. Layout metrics (`FUN_1005c4cb4`, 0x1005c4cb4; table filled by `FUN_1005c42fc`, 0x1005c42fc): 52 layout numbers keyed by layout kind 0, 1, 2 or 3+, accessibility text size and width 754. Includes values 200/140, 110/95/130, 40/32/50, 20/33, 60, 4, 24, 12, 9, 17, 2/6, 7/12, 13/12/14, 22/23/36/16, 32/25 and font metrics. These are geometry for Queue and Lyrics, not timing.
6. Motion artwork eligibility (`FUN_10025ac18`, 0x10025ac18): aspect thresholds 1.75 (square up to), 2.2 (tall up to), 1.4/1.3 minimums with height 1000. Not an animation; it gates motion covers.
7. Idle timer (`FUN_10069e350`, 0x10069e350): screen stays awake when playing (state 2) and in mode case 1.
8. Queue, shuffle and repeat button state (`FUN_1001bec88`, 0x1001bec88): visibility and colours only; no motion.

Timing constants present in this file: none. Springs, durations, curves and animation option flags: none.

Most important addresses:
- 0x1001bf054 (`updateLyricsButton`: lyrics button transform and enabled state)
- 0x10030655c (scrubber drag: expanded transform, time callbacks, VoiceOver)
- 0x10069f494 (backdrop pause and resume rules)
- 0x10069dcec (full-screen lyrics timer)
- 0x1005c4cb4 and 0x1005c42fc (layout metrics table, 52 doubles)
- 0x10025ac18 (motion artwork aspect thresholds)
- 0x10069e350 (idle timer)
- 0x1001bec88 (queue, shuffle and repeat buttons)
