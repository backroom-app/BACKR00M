# Port plan: Apple Music.app Now Playing (iOS 27.0.1, 24A446) into Backroom

Target: Music.app's own player only. Sources: Haiku notes in `reads/` (+ `reads/partial/`), raw decompiles `/home/user/ghidra-out/np/<addr>.c`, `values.md` (binary-resolved lazy globals), class dump + swift dump.

Evidence tags used below:
- RAW = I re-read the value in `/home/user/ghidra-out/np/*.c` for this plan.
- VALUES = resolved in `values.md` from swift_once initializers (verified).
- NOTE = only from a Haiku note, not re-checked.
- INFER = my or the notes' interpretation.

Pending notes (mini player partial is already usable; queue 1-2, lyrics 1-2, controls-3 are partial): section 6 lists what to expect.

---

## 1. What Music.app's player is

### 1.1 Class map (Swift module `Music` unless noted)

| Class | Owns | Key addresses |
|---|---|---|
| `BottomPlayerViewController` (mini bar; code-only, `loadView` makes a private UIView subclass whose `sizeThatFits` clamps width to [400,690], height 64) | shuffle/reverse/playPause/skip/repeat buttons, route button + `MPRouteLabel`, queue/lyrics/context buttons, `nowPlayingItemStackView` (`TrackTitleStackView`), `artworkView`, `motionArtworkManager`, `transportControlsController`, long-press (2 touches, 2.0 s) gesture, drag/drop. Installed as a tab accessory (`UITraitTabAccessoryEnvironment`, `lastSpecifiedTabAccessoryEnvironment`; INFER, install point not read) | init 0x1002a10b0, viewDidLoad body 0x100033904, layout 0x10003a98c, bounds change 0x1002a39e0, tiers 0x10005e764 / 0x1002a324c, shuffle-repeat alpha 0x100033484, trailing buttons 0x100072284 |
| `NowPlayingViewController` (the full player; UIViewController, `ICEnvironmentMonitorObserver`) | `controlsViewController` (child), `backgroundView`, `animatedBackgroundView(+Container)` (MusicLyricsBackgroundView / Backdrop), `containerView`, `morphingMotionArtworkContainer` + `morphingMotionLayoutGuide` (+ dynamic/full-screen constraint sets), `mode` (queue/lyrics/regular), `layoutType`, `animationData`, queue VC and lyrics VC as children, `timeLabel` (internal debug) | viewDidLoad body 0x1006a7a28, viewWillAppear 0x1006aeec0, viewIsAppearing 0x1006af1c8, viewDidAppear 0x1006af73c, viewWillDisappear 0x1006b0138, viewDidDisappear 0x1006b0974, layout 0x1006b0bd8, size transition 0x1006b1e54, style/background 0x10069e5e4, presentQueue 0x1006ab080, presentLyrics 0x1006ad080 |
| `MusicNowPlayingControlsViewController` (ObjC name; Swift `Music.NowPlayingControlsViewController`) | grabber (`UIGrabber`), dismissButton, reactionButton, context/favorite system buttons, audio-trait badge, shuffle/repeat, left/playPause/right transport buttons, lyrics/queue buttons, queueModeBadge, routeLabel, `routeSharePlayTogetherControl`, `timeControl` (PlayerTimeControl), volumeSlider, `attributionView`, `titlesStackView`, `artworkView` (NowPlayingContentView), `artworkLayoutGuide`/`contentLayoutGuide`, glissando data source, `specs` (0x1a0 bytes) + `pendingLayoutFrames` (0x3a0 bytes), own `AnimationData` (topContainerViewSnapshot, position/firstPhase/secondPhase opacity/artwork/layout animators) | init 0x100198f48, loadView 0x100199f7c, viewDidLoad body 0x10019a094, layout 0x1001a6930, show/hide 0x1001b7cd0, item change 0x1001a857c, audio badge 0x1001adf3c |
| `NowPlayingContentView` | `MusicCoreUI.Artwork.View`, containerView, square-motion container/keyframe/snapshot, shadow, corner | init 0x100060bc4, layout 0x1000452f8, corners 0x10004716c, shadow 0x1000469ac |
| `NowPlayingArtworkView` | full-bleed artwork background; drives MediaCoreUI `NowPlayingCustomArtworkBackgroundView` with blur/scrim/replica config | layout 0x1006f4598, effect config 0x1006f53e0, init 0x1006f2e48 |
| `PlayerTimeControl` (+ `.TimeLabel`, `.LiveTrack`) | `MusicCoreUI.SliderView` slider, elapsed/remaining labels, Live pill, scrub announcement task, `PlaybackTimeObserver` | build 0x100305170, refresh 0x1003085c4, fonts 0x1003087cc, live layout 0x100307b78, gradient 0x1003094b0 |
| `NowPlayingBottomScrubber` | 2.5/3 pt non-interactive progress bar | 0x100926f6c, 0x1009272c4, 0x1009277f4 |
| `ArtworkSmartTransition` (`.Renderer`, `.Mask`) | Metal artwork transition between songs (MTKView) | per-frame 0x10014c3c8, wrapper 0x10014c118 |
| `MorphingMotionArtworkContainer` / `MorphingMotionArtworkState` | motion-artwork frame state with SwiftUI withAnimation | layout 0x1006c2c20 |
| `MotionArtworkManager` / `MotionArtworkMetadataService` | motion data publishers | init 0x1002cc2a8, subscriptions 0x1002cf088 |
| `NowPlayingQueueViewController` (+ `CollectionView`, `CompositionalLayout`, `DataSource`, `PlayingHeaderView`, `NowPlayingQueueFooterView`, `AutoPlayBackgroundView`), cells/headers | Up Next queue, history, autoplay; `SectionType` = history, playing, queue, upNext, autoPlay, controls | collection view 0x1002d36dc, data source 0x1002e5220, tap 0x1002efb04, play intent 0x1002ee974, empty state 0x1002dadf0 |
| `MusicNowPlayingLyricsViewController` (`UIViewControllerTransitioningDelegate`) + `LyricsX.SyncedLyricsViewController`, `SyncedLyricsLineView/Layer`, `StaticLyricsViewController` | lyrics page | viewDidLoad 0x100284084, setNowPlaying 0x100281dd0, synced VC 0x100ee6c98, anim driver 0x100e64968 |
| `TrackTitleStackView` (MusicCoreUI; `NowPlaying.TrackTitleStackView`) + `Gliss.Transition` | title/subtitle stack, marquee, gliss track-change transition | layout 0x10003db28, gliss math 0x100dad5e8 |
| Buttons: `NowPlayingTransportButton`, `NowPlayingShuffleButton`, `NowPlayingRepeatButton`, `NowPlayingTransitionsButton`, `NowPlayingAttributionView`, `NowPlayingRouteSharePlayTogetherControl`, `BackdropView`/`PassthroughView` | | see section 3 |
| MediaCoreUI (used by Music.app) | `NowPlayingCustomArtworkBackground(View)` (+Blur/Scrim/Replica), `NowPlayingArtworkBackground`, `NowPlayingArtworkRestrictionsMonitor`, waveform, progress rings, tip bubbles | thunks only in other-1 |

Enums (swift dump, RAW): `NowPlayingViewController.Mode {queue(data), lyrics(data), regular}`, `.Destination {currentItem, lyrics, queue, sharing, sharePlayTogether}`, `.LayoutType {compact, compactExtended, regular, regularExtended}` (= 0..3), `NowPlayingControlsMode {regular, collapsed, collapsedExtended, compactSplitView, splitView}`, `BottomPlayerViewController.ContentMode {compact, regular, wide, wideTall}`, `NowPlayingControlsViewController.TopView {topContainer, artwork}`.

### 1.2 Presentation and dismissal from the mini player: MOSTLY UNKNOWN
Known:
- Mini bar is a tab-accessory style bar, not a popup bar (INFER from `UITraitTabAccessoryEnvironment`; Backroom's MCUI port already mounts via `UITabBarController.bottomAccessory`).
- Mini tap path is NOT in any note: buttons (touchUpInside/primaryAction/menu) handlers FUN_1002a1d8c, FUN_1002a1f7c, FUN_1002a7d4c and the preview-commit path FUN_1002a7c8c (referenced at miniplayer.c:4014) are not exported to `np/`. No `present`, `pushViewController` or `UIViewControllerTransitioningDelegate` appears in the mini batch. Other entry points: `ApplicationMainMenu.showNowPlaying` 0x10031927c -> FUN_10092d970(arg 5) / FUN_10092d950(arg 0) (`PresentationKind.NowPlayingDestination`), `PlaybackController.nowPlayingPresentationDescriptor` (field +0x38, MusicCore), `_initiatePlaybackForItem:shouldPushNowPlaying:`, `shouldPushNowPlayingOnNextPlaybackManagerCall`.
- NowPlayingViewController uses the transition coordinator on disappear (0x1006b0138 animateAlongside, block FUN_1006c8034, completion thunk FUN_100420708) and has `isAnimatingDismissal`, `dismissalObserver`, `didActivateObserver`.
- Controls VC: `adaptivePresentationStyleForPresentationController:traitCollection:` returns -1 (0x1001c7af8, NOTE; value is UIModalPresentationNone, INFER) so popovers stay popovers. grabber hidden when `presentingViewController == nil` (0x1001a1f68, NOTE). Programmatic dismiss: `dismissViewControllerAnimated:YES` in 0x10062e090 (NOTE).
- Open/close artwork motion is NOT a snapshot fly in code seen so far: artwork frames come from `artworkLayoutGuide` / `morphingMotionLayoutGuide` constraint swaps (0x1006a31f0, RAW lines present) plus `MorphingMotionArtworkContainer`.
Conclusion: the open/close transition is the single biggest unknown. Unit P2 starts with a fetch pass (section 4A) before any code.

### 1.3 Value ledger (every concrete value found)

Verified in raw (RAW) or in values.md (VALUES):

| Value | What | Address | Status |
|---|---|---|---|
| spring mass 1, stiffness 300, damping 40, v0 (0,0) | controls show/hide (default branch), `UISpringTimingParameters initWithMass:stiffness:damping:initialVelocity:` | 0x1001b7cd0 (line 359) | RAW |
| spring mass 1, stiffness 986, damping 62 | controls show/hide (second branch, selected by `local_12c & 1`; which of hide/show unresolved) | 0x1001b7cd0 (line 364) | RAW (mapping INFER) |
| same spring 1/300/40 as global DAT_1014d2e38 | item-change fades: `animate(withSpringTimingParameters:delay 0)` | 0x1001a857c, init 0x1005c47f4 | VALUES |
| CAMediaTimingFunction(0.75, 0, 0.25, 1), duration 0.25, delay 0 | item-change fades: `animate(withTimingFunction:duration:delay:...)` (the 0.25 s is the duration of THIS call, RAW lines 356, 525) | 0x1001a857c, global DAT_1014d2e30, init 0x1005c4888 | VALUES + RAW |
| motion artwork cross-fade: `Animation.easeInOut(duration: p*0.7)`, `.delay(p*0.3)` when `viewSupportsMotionBackground` clear, else delay 0; p = caller duration | | 0x1006a3314 (RAW lines 291-294) | RAW |
| background alpha animator: duration 0.3, cp1 (0.42, 0), cp2 (0.58, 1.0) (`UIViewPropertyAnimator(duration:controlPoint1:controlPoint2:)`) | | 0x10069e5e4 (line 199) | RAW |
| morph shrinkFactor 0.95 when layoutType == 1 else 0.73 | | 0x10069e5e4 (lines 304-306; condition NOTE) | RAW (values) |
| transport highlight: indicator 44 pt, scale 1.4, alpha 0; un-highlight 0.47 s, final 0.2 s, curve arg 2 | | 0x10041c310, 0x10041c814 (RAW durations) | RAW |
| square artwork show/hide 0.15 s; dead branch 3.0 | | 0x1006b5290 (lines 110-113) | RAW |
| ArtworkSmartTransition: t = clamp((now-start)/(UIAnimationDragCoefficient*3.0)), envelope 4.8*min(v,1-v) clamped 0.6, uniforms (v+randomSeed, min(e,0.6), v*1.3), style 1 reverses | | 0x10014c3c8 (lines 94-120) | RAW |
| layoutType rule (w = FUN_1006b18c0, h = param): if w>=852 and h<=600 and w/h>=2 -> 1; else if w/h>=1.25 -> (h<669 ? 1 : 3); else (w>600 and h>=1000 ? 2 : 0) | iPhone portrait = 0 (compact), iPhone landscape = 1 | 0x1006b0bd8 (lines 236-275, my decode) | RAW |
| artwork corner radius: mode top bits 0: 7.0 (regular h-size class) / 5.5 (compact); bits 1: 10.0; continuous curve | | 0x10004716c | RAW |
| NowPlayingArtworkView box: h = min(availH/0.45754, availW*4/3); offset factor -0.37646; 0.166 | | 0x1006f4598 (lines 158, 206, 214) | RAW |
| scrim opacity 0.6 (state in {3,4}) else 0.4; replica min scale 4.2; blur max intensity 0.9; intensity curve sample at 0.15; blur length = (50/2048)*width if width > h else 8 | | 0x1006f53e0 (0.6/0.4 RAW line 238-240; DAT_1014d3650 VALUES) | RAW + VALUES |
| mini tiers: contentMode = 1 unless regular h-size class; tier 2/3 test `scaledValue(body, 64) >= 64.0` | | 0x10005e764 | RAW |
| mini margins 3/8 (vertical), 14/16 (horizontal) by tier | | 0x1002a324c (lines 49-55) | RAW |
| mini layout: buttons 32 (tier<=1) / 36; spacing 12 / 8; trailing buttons 42 / 48; top inset 6 / 1; bottom 2 / 0; label edge 8; label gap 2 / 10; shuffle/repeat visible if width > 594; queue/lyrics visible if width >= 640; sizeThatFits clamp 400..690, height 64; route hit insets -20; compression 752; long press 2.0 s | | 0x10003a98c, 0x100033484, 0x100072284, 0x1002a5c30 | NOTE |
| shadow presets: opacity/radius/offset 0.18/15/15; 0.45/24/12; 0.12/8/4; path radius 6.0; motionAnimationDuration 0.15 | | 0x1000469ac, 0x1000452f8, 0x100060bc4 | NOTE (field order INFER) |
| scrubber: elapsed track white @0.45, max content size AccessibilityLarge, time font 12 semibold scaled, Live label footnote bold, pill radius h/2, erase band = (liveLabel.w+8)/liveTrack.w, gradient stops [0,0.5-p,0.5+p,1] p = 0.125; label constant 22; PlaybackTimeObserver UIUpdateLink 30 fps; bottom scrubber 2.5 pt (scale>1) / 3.0 | | 0x100305170, 0x1003094b0, 0x100307b78, 0x100c2aad4, 0x1009277f4 | NOTE |
| controls: leftButton/rightButton symbols backward.fill / forward.fill 68 pt weight code 5, hit insets (-25,-30,-25,0)/(-25,0,-25,-30); audio badge insets 2.5/7, image padding 4, radius 5; shuffle/repeat glow opacity 0.4 radius 6 white; repeat radius 7 continuous; disabled tint alpha 0.5; transport hit-rect min (0,36) | | 0x10019a094, 0x1001adf3c, 0x10003a02c, 0x100933710, 0x10041cd00 | NOTE |
| title attributes: subheadline/labelColor, subtitle footnote/secondaryLabel, marquee gap 32; fade gradient [black,clear,clear,black] destOut | | 0x100dac6d8, 0x100040630 | NOTE |
| gliss: slide x = p*width, fade 1-p, scale 1+0.1p / 0.9 + 0.1p | | 0x100dad5e8 | NOTE |
| queue present: reduce-motion path is `UIView transitionWithView:duration:options:animations:completion:` (FUN_10102f500) with options 0x500000 = UIViewAnimationOptionTransitionCrossDissolve (5<<20, INFER from UIKit constants); lyrics duration 0.3 (RAW 0x3fd33...), queue duration literal 0x33 (~0 s) | | 0x1006ab080 line 184, 0x1006ad080 line 179 | RAW |
| layout constants: queue bottomContentInset +64; top 65 when layoutType==1; leading/trailing 8 when layoutType>=3; leading margin 38 when layoutType != 1; narrow insets (0,8,0,42); constants 16/4/28/42 | | 0x1006ab080, 0x1006b2948, 0x1006b19a8 | NOTE |
| lyrics anim driver: cubic (0.33,0,0.2,0.1) 0.12 s for blur/brightness; kinds 1-4 0.33 s ease; frame rate 80/120/120; blur min(distance+3, 4); 0.1 s lookahead; 30 fps link; drag 0.2 s; idle 3.0 s | | 0x100e64968, 0x100ed1f9c, 0x100ecc1f4 | NOTE |
| lyrics line highlight spring mass 1 stiffness 322 damping 24 (inferred mapping); unhighlight 2/300/50 | | 0x100e9cdac (lyrics-1 partial) | NOTE (INFER) |
| backdrop gradient mask: CAMediaTimingFunction (0.2, ...) args 0.2/1.0/0.8, 4 locations, black alpha 0 / opaque | | 0x100482468 | NOTE |

Corrections to the notes (found while checking raw):
1. npvc-2/queue notes say presentQueue/presentLyrics animate "0.25 s slide". Raw shows only ONE animate call in each (the reduce-motion cross dissolve). The normal path is driven through `AnimationData` animators (position + opacity `UIViewPropertyAnimator`s, ivars `positionAnimationDescriptor`, `opacityAnimationDescriptor`, `isReversed`) built in unread helpers. Do not port a 0.25 s slide.
2. DAT_1014d2e38/e30 are not queue/lyrics params; they belong to the item-change fades in 0x1001a857c (VALUES).
3. layoutType 65/8 branches (1, >=3) do not apply on iPhone portrait (layoutType 0); 38 margin does.

---

## 2. Integration with Backroom

- New case in `Backroom/Views/NowPlaying/NowPlayingHost.swift`: `case lnPopup, native, mcui, musicNP` (raw `musicnp`, `AMR_NP_HOST=musicnp`, same `LaunchSwitch`, Debug-only env as today). `NowPlayingHostMount.body` gets a `.musicNP` branch mounting `MusicNPMount`. Keep `.mcui` untouched until the owner retires it. Unlike `.mcui`, MusicNP needs no `MCUI_LIVE`/Apple-internal flags: it is a Swift re-implementation, so it compiles in plain, Debug and Release (CLAUDE.md Release rule). Only backdrop reuse touches MCUI types (see below).
- Folder: `Backroom/Views/MusicNP/` (matches the Nov 25 handoff note). Files by Apple class: `MusicNPMount.swift`, `MusicNPSession.swift`, `BottomPlayer*.swift`, `NowPlayingVC*.swift`, `ControlsVC*.swift`, `PlayerTimeControl*.swift`, `QueueVC*.swift`, `LyricsVC*.swift`, `TrackTitleStack*.swift`, `ArtworkSmartTransition*.swift`. House rules from the MCUI run apply: only `// 0x<addr>` / `// UNREAD 0x<addr>` comments, Apple ivar names, no stand-in values, Swift 6 strict build (not just typecheck), `unread_` stubs allowed to crash, one fix per commit, gate green. Numbers: CLAUDE.md says Design.swift holds raw numbers; the MCUI port is exempt by name in several rules; propose the same exemption for `Views/MusicNP` (open question Q3).
- Reusable plumbing from `Views/MCUIHost`:
  - `MCUIMount` pattern: `.tabViewBottomAccessory { TabBarControllerProbe { ... } }` + `UITabBarController.bottomAccessory` (public iOS 26 API) -> reuse as is for the mini bar host (P1).
  - `MCUISession` shape (attach once, idempotent, `setOpen`), `MCUIMiniSwipe` (skip swipe, CLAUDE.md names it exempt; reuse for mini/artwork swipe), `MiniBarFrame.shared.bar`, `TabBarStripBlocker`, `TouchlessRepresentable`.
  - `MCUIFeed` / `MCUIFrame` pattern: one pure projection of `PlaybackCoordinator` (`currentTrack`, `isPlaying`, `duration`, `volume`, `repeatMode`, `isShuffled`, `queue`, `queuePosition`, `playbackRate`, `isCrossfadeEnabled`) + clock extrapolation (`MCUIFrame.Time`, no 5 Hz writes). New `MusicNPFrame` should copy this idea (Apple's own `PlaybackTimeObserver` extrapolates too, 0x100c2aad4). Do not reuse `MCUIFrame` types (they are `MCUI_LIVE`).
  - `BackroomAccessories` / `MiniBarMenu` (context menu rows), `AirPlayRoutePicker`, `SystemVolume.playerVolume(for:)` (mandatory for any volume slider), `StartPlayback` (mandatory for queue taps), `LibraryJump`, favorites via `LibraryState.apply`.
  - Not reusable: `BackroomController: MCUI.NowPlayingController`, `BackroomLookup`, view-model writers.
- MediaCoreUI pieces that stay (Music.app uses them): `Views/MCUI/MCUIBackdropView.swift`, `MCUICustomArtworkBackgroundLayer.swift` (NowPlayingCustomArtworkBackground blur/scrim/replica; fed by P10), `MCUIWaveform.swift`, `MCUICAPackageView.swift`, `MCUIArtwork*.swift` (`Artwork.View` is MusicCoreUI in Apple; whichever MCUI port exists), progress rings and tip bubbles if present in Views/MCUI, plus `Views/NowPlaying/AppleBackdropView`, `BackdropEngine*`, `ChoreographedBackdrop`, `AnimatedArtworkBackground` for the lyrics/animated background. Check each for `MCUI_LIVE` gating before depending on it from plain code (INFER: some are gated; if so, lift the gate for those files only, or put thin protocols in MusicNP).
- Data flow rule: MusicNP views read a `MusicNPFrame` (pure value) and send intents to `PlaybackCoordinator` only through existing entry points (`StartPlayback`, `PlaybackCoordinator+Transport`, `+QueueEdits`). THINK units own this.

---

## 3. Port units

Order = build order. Tags: M = MECHANICAL (Sonnet/Haiku transcription), T = THINK (stronger model). "Blocked" means an unread function (section 4) must be exported first.

### Phase 1: host, mini player, open/close
| ID | Tag | Apple unit and addresses | Inputs / notes |
|---|---|---|---|
| P1 | T | Host + mount: `NowPlayingHost.musicNP`, `MusicNPMount`, `MusicNPSession` (tab accessory install, mini visible, single instance, Swift 6 main-actor) | MCUIMount/MCUISession as template; NOT a transcription |
| P2 | T | Open/close presentation + dismissal (mini tap -> NowPlayingViewController, grabber/dismissButton, interactive dismiss, `isAnimatingDismissal`, viewWillDisappear coordinator block 0x1006c8034). Blocked on 4A (FUN_1002a7c8c, FUN_1002a1d8c/1f7c/7d4c, FUN_10092d950/970, 0x10062e090 dismissal, FUN_1006bd460) | UIKit presentation plumbing; may need to design our own container because Backroom's tab bar is SwiftUI TabView |
| P3 | M | BottomPlayer layout: 0x10003a98c, 0x1002a39e0, 0x10005e764, 0x1002a324c, 0x100033484, 0x100072284, `sizeThatFits` 0x1002a5c30, `HIO.SizeClass.margin` 0x10006c40c | Needs HIO.BottomPlayer constants (4D) |
| P4 | T | BottomPlayer init + viewDidLoad + appear: 0x1002a10b0, 0x100033904 (1236 lines), 0x1000741d4, 0x10007b65c, 0x10005ae8c, 0x1002a3368, MotionArtworkManager init 0x1002cc2a8 | Combine wiring -> `MusicNPFrame`; drop MPMediaControls/route (use AirPlayRoutePicker) |
| P5 | M | Mini gestures + context menu glue: 0x1002a3d68, 0x1002a3dd4, 0x1002a3dcc, 0x1002a5a60/0x1002a7148 (reuse `MiniBarMenu`), 0x1002a6798 (interaction background color), 0x100036860 (plusL/plusD filters) | Long-press 0x1002a1988 unread |
| P6 | T | NowPlayingViewController lifecycle + init: 0x1006a7a28 (viewDidLoad), 0x1006aeec0, 0x1006af1c8, 0x1006af73c, 0x1006b0138, 0x1006b0974, 0x1006b1e54, 0x1006b24ec, 0x1006c6848 (field defaults), 0x1006a762c | Siri donation, GroupActivities, internal-only gesture are dropped; observer closures FUN_1006c8000..808c unread |
| P7 | M | Layout classification + layout constants: 0x1006b0bd8 (layoutType, lyrics/controls frames), 0x1006b2948, 0x1006b19a8, 0x1006b18c0 | Tables DAT_101115438 (4D) |
| P8 | M | Background/style/animator: 0x10069e5e4 (0.3 s (0.42,0,0.58,1) alpha animator, override style, shrink 0.95/0.73), 0x10069f494 (backdrop pause), 0x10069dcec (lyrics full-screen timer, interval arg unread) | Helper closures FUN_1006c7a1c/7a2c/7a4c |

### Phase 2: artwork
| ID | Tag | Unit | Notes |
|---|---|---|---|
| P9 | M | NowPlayingContentView: 0x1000452f8, 0x100060bc4, 0x10004716c, 0x1000469ac, 0x100039ca4, 0x10005fc9c, 0x100774da0 | Shadow field order INFER; MediaCoreUI rect helpers needed |
| P10 | M | NowPlayingArtworkView: 0x1006f4598, 0x1006f53e0 (791 lines; DAT_1014d3650 = 50/2048 VALUES), 0x1006f2e48 -> drives kept MCUI custom artwork background | |
| P11 | T | Motion artwork + morph: 0x10069d53c, 0x1006a28bc, 0x1006a3314, 0x1006a26b4, 0x1006a1d30, 0x1006a31f0, 0x100198444, 0x10025ac18, 0x1006b5290, 0x1007714c8, 0x1006c2c20 (MorphingMotionArtworkContainer), 0x1002cf088 | SwiftUI withAnimation/Observation; Backroom has no Apple motion video source: decide a no-motion path (Q2). Bit encodings of `artworkTransitionData` unresolved |
| P12 | T | ArtworkSmartTransition Renderer (Metal): 0x10014c3c8, 0x10014c118, drawInMTKView 0x10014c968, init + mesh + pipeline + shader source + `Mask` (unread) | Needs the metallib / shader; where `style`, `randomSeed` come from is unread |

### Phase 3: controls
| ID | Tag | Unit | Notes |
|---|---|---|---|
| P13 | T | Controls viewDidLoad body 0x10019a094 (1674 lines: every control, bindings, haptics, device-orientation, AX observers) + init 0x100198f48 + loadView 0x100199f7c | Split by control while porting; drop reactions/SharePlay/GroupActivities |
| P14 | T | Controls layout 0x1001a6930 (1259 lines) + spec tables: 0x1005c4cb4 (exported), 0x1001d03f0, 0x1001d1304, 0x1001a25ac, 0x1001a27a8, 0x1001d12e8, 0x1001b4994 (vertical offset, table DAT_1010f7c00), 0x1001b33e8 | 0x1a0-byte `specs` static table must be dumped (4D); geometry lives in data |
| P15 | M | Show/hide + gesture gates: 0x1001b7cd0 (springs RAW), 0x1001a1f68, 0x1001a238c, 0x1001a82d8, 0x1001ba8b4, 0x1001aa710 | Which spring is hide vs show: read call site flag (small THINK) |
| P16 | T | Playing-item change 0x1001a857c (887 lines, item compare, fades 0.25 s tf / spring VALUES, time control enable, video view) + 0x1001ad730, 0x1003d5784 | Data-flow into PlaybackCoordinator |
| P17 | M | Audio badge 0x1001adf3c, 0x1001aec18, 0x1001aedec | Backroom: show lossless/lossy only |
| P18 | M | NowPlayingTransportButton: 0x10041c310, 0x10041c814, 0x100046dd4, 0x10041cd00, 0x1000331c8, 0x100039888, setHighlighted 0x10041c7b0 | Indicator color DAT_1014d2db8 (4D) |
| P19 | M | Shuffle/Repeat buttons: 0x1007874e4, 0x100933710, 0x10003a02c, 0x10003a3b8, 0x10003a6dc | Glow trait condition DAT_10131a360 (4D) |
| P20 | M | NowPlayingTransitionsButton (crossfade/automix): 0x10023cf74, 0x10027baf8, 0x10023d2b0, 0x10023d4e8 | Maps to Backroom `isCrossfadeEnabled` |
| P21 | T | Route/SharePlay control + route label: 0x10048d71c, 0x10048e734, 0x10048ed48, 0x10048e808..e9bc | MPRouteButton is private MediaPlayer API; Backroom has AirPlayRoutePicker: substitute; drop SharePlay |
| P22 | M | Attribution view: 0x10048467c, 0x1004849b8, 0x100484854 | Optional (probably unused for local library); constants DAT (4D) |
| P23 | M | TrackTitleStackView: 0x100dac6d8, 0x10003db28, 0x10003ef40, 0x100040630, 0x100daca90, 0x100db06d4, 0x100dadf88, attribute defaults 0x100ce5f2c/0x100ce6020 | Marquee: reuse `MarqueeText`/`FittedMarquee` where equal |
| P24 | T | Title gliss transition + swipe: 0x100dae668, 0x100dae66c, 0x100dae8e0, 0x100dad18c, 0x100dad5e8, glissandoDataSource/glissCoordinator (controls-3 + unread), FUN_10005916c | Gesture + coordinator plumbing; math itself is M |

### Phase 4: scrubber / volume
| ID | Tag | Unit | Notes |
|---|---|---|---|
| P25 | M | PlayerTimeControl build/layout/labels/Live pill: 0x100305170, 0x100307b78, 0x1003087cc, 0x100307f9c, 0x1003094b0, 0x100309420, 0x100307808, 0x10030760c, TimeLabel 0x10030a00c/0x10030994c, hidden/alpha helpers | Constraint list (15) needs a careful read |
| P26 | T | Slider + tracking + clock: `MusicCoreUI.SliderView` (unread), scrub closures FUN_10030a134/10030a13c, scrubAnnouncementTask, 0x1003085c4, PlaybackTimeObserver 0x100c2aad4/0x100c2b378/0x100c2bf90, `AVTimeFormatter` | Maps to Backroom `PlaybackClock`; seek through coordinator; Swift concurrency |
| P27 | M | NowPlayingBottomScrubber: 0x100926f6c, 0x1009272c4, 0x1009277f4, 0x100927730 | Dynamic color FUN_100927100 (4D) |
| P28 | T | VolumeSlider (FUN_1008e527c, unread) | Must go through `SystemVolume.playerVolume(for:)` |

### Phase 5: queue
| ID | Tag | Unit | Notes |
|---|---|---|---|
| P29 | T | presentQueue 0x1006ab080 (917 lines) + AnimationData animators (position/opacity descriptors) | Blocked on 4B (animator helpers) |
| P30 | T | presentLyrics 0x1006ad080 (770 lines) + 0x10069dcec | Same blockers |
| P31 | T | BackdropView (CABackdropLayer "nowPlaying", gradient masks): 0x10048284c, 0x100482468, 0x100482d88 | Private API; Backroom has `AppleBackdropView`/`BackdropBlurMask` to reuse |
| P32 | T | NowPlayingQueueViewController core: 0x1002d36dc, 0x1002e5220 (cell/supplementary providers), snapshot from `PlaybackCoordinator.queue/queuePosition` (queue-1 unread), tap 0x1002efb04, play 0x1002ee974 (must go via `StartPlayback`), item model 0x1004518c8, identifiers 0x100455014, interactive move 0x10045269c/0x100452960 family, drag/drop 0x10031c2d0/0x10031c094 | Diffable data source mapping; Backroom queue edits through `+QueueEdits` |
| P33 | M | Queue cell + headers + footer: 0x1005ea030, 0x1005e99f0, 0x1005eb8ec, 0x1005e9f10, 0x1005eb2a4, 0x1005eaf3c, 0x1005e9e14, 0x1005ec50c, headers 0x100614354, 0x100616e60, 0x1002ed3bc, 0x10060c5d8, 0x10060d7f8, 0x100453dfc, 0x100705500, 0x10070584c, footer 0x100454740/0x1004547f4/0x100452110 | Colors/spacings DAT_1014d2da0.. (4D); trait Bool DAT_10131a360/a380 |
| P34 | M | CompositionalLayout + header push-up: 0x10060f1f0, 0x10060ea94 | |
| P35 | M | Empty state + autoplay background: 0x1002d56f0, 0x1002dadf0, 0x1002e1510 | DAT_10142ef00 (4D) |

### Phase 6: lyrics
| ID | Tag | Unit | Notes |
|---|---|---|---|
| P36 | T | MusicNowPlayingLyricsViewController: 0x100284084, 0x100281dd0, 0x100288820, 0x100288520, 0x100288700, 0x10028a69c, 0x10029db60 | Replace MusicKit ShowLyricsAction with Backroom lyrics store (Views/Lyrics, saved lyrics) |
| P37 | M | SyncedLyricsViewController + manager: 0x100ee6c98, 0x100ee9ee8, 0x100eeb1c0, 0x100edaab4, 0x100ef3900, 0x100ef3c20, 0x100ef3d58, 0x100eeca10, 0x100ecc1f4, 0x100ecc5e4, 0x100ecff70, 0x100eca838 (0x370-byte specs), timestamp label 0x100ee384c/0x100ee2b3c | Backroom must supply per-line (and per-word if available) timing |
| P38 | T | Line layers + animation driver: 0x100e64968 (866), 0x100e6fef4, 0x100e6e6c4, 0x100e9cdac, 0x100e9e5a0, 0x100e9e274, 0x100ed1f9c, 0x100e6c6c8 | CALayer/CoreText/CAFilter (private filter keys), springs mapping unresolved |
| P39 | M | StaticLyricsViewController (static/untimed lyrics) | Unread; export first |

Totals: 39 units; THINK 19 (P1, P2, P4, P6, P11, P12, P13, P14, P16, P21, P24, P26, P28, P29, P30, P31, P32, P36, P38); MECHANICAL 20.

---

## 4. Unread values and functions to fetch

Method for lazy globals (from values.md): the global is set by the `FUN_` passed to the `swift_once` just before the read; export that FUN with `ExportCallTree.java`, seed `^FUN_y$`, depth 1.

### 4A. Open/close and presentation (blocks P2, P29, P30)
- FUN_1002a7c8c (mini preview-commit / present closure), FUN_1002a7014, FUN_1002a1d8c, FUN_1002a1f7c, FUN_1002a7d4c, FUN_1002a1988 (mini handlers).
- FUN_10092d950 / FUN_10092d970 / FUN_10092d990 (`PresentationKind.NowPlayingDestination`), readers of `PlaybackController.nowPlayingPresentationDescriptor` (+0x38).
- Dismissal: NPVC `dismissalObserver` / `didActivateObserver` / `backgroundObserver` closures FUN_1006c806c..808c, FUN_1006c8034 (viewWillDisappear block), FUN_1006c8000/8008/8010 (size-transition blocks), FUN_10005604c, FUN_1006bd460 (delegate notify), FUN_10062e090 (exported in notes; read raw).
- 0x1006b1e54: animator duration (`extraout_d0`) and the exact curve at the call site.
- FUN_1006c4780 (trait-change handler), FUN_1006c7fcc (thermal block).

### 4B. Animator helpers for queue/lyrics transition (blocks P29, P30)
FUN_1006c35bc, FUN_1006c3838, FUN_1006c5678, FUN_1006c56b0, FUN_1006c573c, FUN_1006c5730, FUN_1006c3d8c, FUN_10077e670, FUN_10077eab4, FUN_10085891c, FUN_1006b85bc, FUN_1006b9ed8, FUN_10069fd10, FUN_10069a140, FUN_1006b26c0, FUN_1006b2d8c, FUN_1006b2fd8, FUN_1006b324c, FUN_1002fbefc, FUN_1002fa454; `NowPlayingViewController.AnimationData` / `AnimationDescriptor` users (animator creation, `delay`, `reversedDelay`); controls-side `AnimationData` (topContainerViewPositionAnimator, firstPhase/secondPhaseOpacityAnimator, artworkAnimator, layoutAnimator) writers (controls-3 may cover).
Small: reduce-motion queue literal `0x33` in 0x1006ab080 line 184 (confirm register type; likely 0 s).

### 4C. Springs / curves still unresolved
- 0x1001b7cd0: which spring (300/40 vs 986/62) is hide vs show (flag `local_12c & 1`).
- 0x100e64968: spring kind 0 setters (mass/stiffness/damping mapping and duration; FUN_1010277a0, FUN_1010292a0, FUN_10102bba0, FUN_10102cbe0), option mask 0x120002, FUN_10102a9e0.
- 0x100e9cdac spring parameter mapping; 0x100eca838 scalar roles (0x370 specs).
- 0x1006c2c20: easeInOut duration inside FUN_1006c7c74 / FUN_1006c7c5c.
- `Corner.large` numeric radius (getter 0x100d1ff2c; value in its swift_once init).
- `NowPlayingCustomArtworkBackgroundView.Animation.spring(stiffness:damping:)` / `.linear(duration:)` argument values at call sites (0x1006f4598 calls FUN_1006f7eec etc.).
- 0x10069dcec timer interval (caller register), 4.0 argument in 0x1006af73c.

### 4D. DAT_/PTR_ globals (lazy globals: read the swift_once initializer named)
| Global | Used for | Where |
|---|---|---|
| DAT_1014d2e38 / DAT_1014d2e30 / DAT_1014d3650 | RESOLVED, see values.md | 0x1001a857c, 0x1006f53e0 |
| DAT_101115438 (table) | per-layoutType offset | 0x1006b19a8 |
| DAT_1010f7c00 (table, index currentLayoutType*8) | controls vertical offset clamp | 0x1001b4994 |
| 0x1a0-byte static `specs` table and FUN_1001d1304 (0x3a0 pending frames) copied in 0x100198f48 | all controls geometry | read the static bytes + FUN_1005c42fc once-init |
| DAT_1014369f8, DAT_101436a08, DAT_101436a18 | attribution insets/gaps | 0x1004849b8, 0x100484854 |
| DAT_101436db8, DAT_101436dc0, DAT_1014d2b90, DAT_1014d2b98, DAT_1014d2ba0 | route/SharePlay sizing, corner, constraint constants | 0x10048ed48, 0x10048d71c |
| DAT_1014d2768, HIO.BottomPlayer `Ornament.overlappingHeight`, `Ornament.offset`, `buttonSpacing`, `contentHorizontalPadding`, `size(dynamicTypeSize:)` (0x100d09b18..0x100d09eec), `HIO.SizeClass.margin` (0x10006c40c) | mini bar gaps/margins | 0x10003a98c, 0x1002a5c30 |
| DAT_1014d2db8 (transport/indicator/leftRight tint), DAT_1014d2dc0 (audio/time tint), DAT_1014d2dc8 (queueModeBadge bg), DAT_10143a550 | colors | 0x10019a094, 0x10041c310, 0x1001adf3c |
| DAT_1014d2da0, 2da8, 2db0, 3030, 3038 (paragraph/line spacing), 3040, 3048 (explicit badge spacing), 3050 | queue cell colors/spacing | 0x1005e9f10, 0x1005eb8ec, 0x1005e99f0 |
| DAT_10142ef00 | empty-state offset | 0x1002dadf0 |
| DAT_10131a360, DAT_10131a380 (UITrait keys), FUN_10069c590 predicate `(v & 0xfe) == 2` | the "Bool trait" gating glow, plusL filters, header backgrounds, separator, transitions button | many (0x10003a02c, 0x1005eb8ec, 0x100616e60, 0x10023d2b0) |
| DAT_1014d7e28 | timestamp label shadow opacity | 0x100ee384c |
| DAT_1014d3728 + FUN_1009856fc (signpost), FUN_101016300 | smart-transition debug hook | 0x10014c3c8 |
| DAT_10143d6b0 (+ key string) | bool preference cache (lyrics related) | 0x100629748 |
| DAT_101463110, DAT_101463148 | metadata only | skip |
| FUN_100927100 (dynamic color light/dark) | bottom scrubber color | 0x100926f6c |
| Scrubber constraint list (15) in 0x100305170 + liveLabel/liveTrack constants | layout | re-read raw |
| FUN_1006b18c0 return value (width?) | layoutType input | 0x1006b0bd8 |

### 4E. Unexported classes/functions needed
`MusicCoreUI.SliderView`, VolumeSlider FUN_1008e527c, FUN_10030a134/10030a13c, `ArtworkSmartTransition` Renderer init + shader library + `Mask`, `StaticLyricsViewController` (0x10032becc), `MPCPlayerResponse` queue-1 (cell provider FUN_100300e7c, header provider FUN_100300e84, FUN_100300e8c/e94), `GlissandoDataSource`/`glissCoordinator`, `MarqueeView`, `UIUpdateLink` helper `addAction` (0x100e40958), `MusicCoreUI.Artwork.View` internals only if our MCUI Artwork differs.

---

## 5. Open questions for the owner (keep few)
1. Open/close: Music.app's mini-to-full presentation is not decoded yet. If it turns out to be a stock UIKit/tab-accessory system transition (not custom code), should Backroom still reproduce it via our own container (needed on SwiftUI TabView) even if it cannot be pixel-identical?
2. Motion artwork (Apple editorial video) has no Backroom source. OK to port the structure but run the static-artwork path only (square-keyframe / `shouldShowMotionBackground` false)?
3. May `Backroom/Views/MusicNP` be exempt from the number/no-delay/force-cast lint rules like the MCUI port, with the same `// 0x<addr>` comment convention?

---

## 6. Expected from the notes still being written
- mini player (partial exists): full-notes summary above; remaining: handler bodies are not in that batch (see 4A).
- queue-1/2 (queue-2 partial present): cell provider and supplementary provider bodies, section snapshot building, `didSelectItemAtIndexPath` 0x1002efb04, context menu 0x1002fe560, compositional layout, headers (0x100614354, 0x1005ea030, 0x10060f1f0, 0x10060ea94), interactive movement, drag/drop. Expect no shuffle/repeat UI and no swipe actions. Likely supplies P32-P35 addresses and header/cell constants (artwork top 10, stack -3/-4, footer 1/displayScale).
- lyrics-1/2 (partial present): `MusicNowPlayingLyricsViewController` viewDidLoad/layout, line highlight spring (mass 1, stiffness 322, damping 24 INFER; unhighlight 2/300/50), `SyncedLyricsViewController` viewDidLoad 0x100ee6c98, per-frame update 0x100ecff70 (30 fps), scroll snap, timestamp label, 0.2/0.25/3.0 s timings. Still missing: lyrics open/close transition (UIViewControllerTransitioningDelegate methods), word-glow drawing.
- controls-3 (partial present): audio badge state/image helpers, shuffle/repeat symbol helpers, glissando/swipe wiring possibly, `FUN_1001b33e8`, `FUN_1001b4204`, `FUN_1001bb7bc`; may reveal controls-side AnimationData animators (queue/lyrics transition).

## Owner answers (Dec 16)
- Open/close: copy Music.app's motion on our own container even if it is a stock iOS transition. "Make sure you're right": decode the mini player tap handlers (FUN_1002a7c8c, 1002a1d8c, 1002a1f7c, 1002a7d4c) and PresentationKind.NowPlayingDestination (FUN_10092d950/970) before calling it stock.
- Artwork: port still and motion artwork together in the first pass.
- The new MusicNP folder gets the same lint exemptions as the MediaCoreUI port (literal port of Apple's values).
