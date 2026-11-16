# Now Playing open/close: Apple's implementation (iOS 27.0.1)

Read from Apple's code, not recordings: MediaCoreUI + UIKitCore in the iOS 27.0.1 (24A446)
shared cache, `reverse/dsc-24A446`. Tools and the annotated disassembly: `reverse/dsc-tools/`
(`dscdis.py` whole image, `funcdis.py <image> <addr>` one function, `keypath.py` key paths,
`classmethods.py` ObjC method lists). Addresses below are MediaCoreUI unless noted.

## Structure

One SwiftUI view draws BOTH the mini player and the full player. It switches layout on
`NowPlayingViewModel.Presentation.playerStyle` (`.mini` / `.fullScreen`). The open is that
style flip animated on UIKit's sheet spring while UIKit grows the sheet's frame from the
mini player's frame. Nothing is snapshotted or flown between two screens.

## Presentation (expand, 0x1ce1b61e8, logs "NowPlayingViewController expanding")

1. `dismissMenu`
2. `vc.modalPresentationStyle = .formSheet` (2), `vc.transitioningDelegate = <delegate>`
3. `sheet.delegate = …`, `_setWantsFullScreen: YES`,
   `_setAllowsInteractiveDismissWhenFullScreen: NO` (YES after landing),
   `_setShouldDismissWhenTappedOutside: YES`
4. `_setCornerRadiusForPresentationAndDismissal: 0.5 * WindowProperties.miniPlayerContainerSize.height`
   (flight starts as a capsule the mini player's height)
5. `WindowProperties.grabberTopPadding = sheet._grabberTopSpacing`; `Lifecycle.transitionPhase` set
6. `presentViewController:animated:YES`

Sheet surface (0x1ce1b6a6c): `_setLargeBackground:` / `_setNonLargeBackground:` = clear; the
view's background = `_Glass(.adaptive(style: userInterfaceStyle), smoothness:)` with
`.flexible(true)`.

## Animation controller

`NowPlayingViewController.AnimationController : _UISheetAnimationController` (UIKit private).
Delegate (0x1ce1c1e00 present / 0x1ce1c1efc dismiss) sets only `sourceFrame` (= mini player
frame in window space, 0x1ce1bac2c) and, for dismiss, `isReversed = YES` +
`addNoninteractiveCompletion:`.

UIKit `_UISheetAnimationController.interruptibleAnimatorForTransition:` (UIKitCore 0x185591130):
`UIViewPropertyAnimator(duration: transitionDuration, timingParameters: sheet spring)`; snaps the
presented view to `sourceFrame` without animation, animates its frame to the full frame
(`layoutTransitionViews`, `_setFrameIgnoringLayerTransform:`); `metrics
addAlongsideAnimations:forSheetTransition:context:`; nil sourceFrame -> `defaultSourceFrameProvider`
or offscreen. Interactive: frame follows `interactiveFrame`.

Apple's override (0x1ce1bbc4c) calls super, then `addNoninteractiveAnimations:` with a block
(0x1ce1bbe84 -> 0x1ce1bc3c4) that, when not interactive, runs
`withAnimation(.spring(response: p._response, dampingFraction: p._dampingRatio))` and flips
`transitionPhase`; 0x1ce1b9f0c does the same for `playerStyle`.

## Spring (one clock for everything)

`_UIPresentationControllerDefaultVisualStyleProvider.sharedInstance.defaultSheetMetrics
.transitionSpringParametersHighSpeed: NO` -> dampingRatio **1.0**, response **0.3441442326 s**
(= mass 1, stiffness 1000/3, damping ~36.5; ~95% at 0.34 s, settled ~0.6 s). Measured on the
phone at runtime (AMR_SHEETSPIKE log). highSpeed: YES = 0.8 / same response.

## State machine (`NowPlayingViewModel.Lifecycle.transitionPhase`)

`expanding`, `expandingAfterCancelledDismissal`, `expanded`, `dismissingInteractively`,
`collapsing`, `collapsed`. Set by: expand, present completion, the interaction watcher
(`transitionCoordinator.notifyWhenInteractionChanges` + `animateAlongsideTransition`; a
cancelled swipe stops the animator and starts a new `UIViewPropertyAnimator`), collapse
("triggering collapse", waits on a Combine signal then `dismissViewControllerAnimated`),
"collapse began" / "collapse ended". Which case each site writes is inferred from the
function, not yet read from the closure bodies.

## Not part of the flight

`UISpringTimingParameters(duration: 0.4, bounce: 0)` (0x1ce07e428) animates the scrubber's
`setCurrentValueVisualEffect:` (AVKit `AVMediaTimelineControl`). Music.app's own springs
(m1 k450 c45, k350 c40, k300 c40) are the lyrics/queue/controls mode switches inside the sheet.

## SwiftUI side: how the content morphs (from the compiler's `Body` types + call sites)

ONE hosting controller holds ONE `NowPlayingView` tree. NowPlayingViewController moves that
hosting controller between containers (0x1ce1b57ec: willMove/removeFromParent/addChild +
re-add view): into the sheet from the present delegate (0x1ce1c1e00), back into the tab
accessory (`CollapsedTabAccessoryViewController`) when the dismissal ends (0x1ce1c1d00,
0x1ce1b9694). So the live mini-player layout enters the sheet at the mini player's frame.

```
NowPlayingView = ZStack {
    ArtworkPlaceholder (ignoresSafeArea)        // background slot
    ArtworkView .zIndex                          // THE artwork, drawn once
    if … { FullScreenContentView .opacity .overlay(OverlayView) }
    HeaderDismissButton
    MiniPlayerView
    VideoArtworkView
    TrackSectionsTouchDetectionView, BackdropConditionObserver
} .background(BackdropLayerView) .environment(namespace) .environment(playerStyle)

MiniPlayerContentView = HStack {
    LeadingView( Artwork = Color.aspectRatio.frame.overlay(ArtworkPlaceholder) )  // mini slot
    CenterView (titles) ; TrailingView (buttons)
} .modifier(ExpandsNowPlayingModifier)

ArtworkPlaceholder = Color.clear.matchedGeometryEffect(id: ArtworkGeometryID)   // a slot
ArtworkContainerView = custom Layout(scale) { ForEach(geometryIDs) { ArtworkPlaceholder } }
ArtworkView = Color.clear.background(BackgroundArtwork).overlay(PrimaryArtworkView)
              .opacity .matchedGeometryEffect(id: geometryID, isSource: false)
              .ignoresSafeArea .compositingGroup .allowsHitTesting(false) .id(currentItemID)
PrimaryArtworkView = Color.overlay(image).aspectRatio.ArtworkStyleModifier.ArtworkCornerModifier
              .opacity .modifier(MiniPlayerArtworkOpacityAnimation(playerStyle, presentationStyle))
```

`ArtworkGeometryID`: primary, background, header, video. The artwork FOLLOWS the slot with its
id (isSource:false at 0x1ce0106ec ArtworkView, 0x1cdec1990 VideoArtworkView); slots live in
the mini player and in the full layout. Flipping `playerStyle` under the sheet spring moves the
slots; the one artwork glides after them. Other matched pieces: platter
"trackSectionsPlatter.expanded"/".collapsed" (.frame, follower), mini "leadingAccessory" /
"trailingAccessory" (.position, sources). Pieces in only one layout use
`.transition(.asymmetric(...))` opacity/offset.

### Layering inside NowPlayingView's ZStack (zIndex read from body, 0x1cdec7cd0)

- 49: background artwork slot (ignoresSafeArea)
- 50: full-screen layer: Color.clear + overlay(artwork/content), `.background` = backdrop
  ("com.apple.MediaCoreUI.backdrop"), hosted content
- 200: mini player (own `.colorScheme`, accessibilityHidden when inactive, `.offset(x:y:)` and
  `.disabled` driven by observed state, `.transition(...)`)
- 1000: dismiss grabber button ("dismissalGrabber", borderless, lift hover)
Mini and full layers coexist during the flight; which fades how is decided by observed
`playerStyle` / `transitionPhase` reads (exact curves not decoded: measure from recordings).

## Open items

- When `FullScreenContentView` / `MiniPlayerView` are shown or hidden (the `_ConditionalContent`).
- `ArtworkContainerView.Layout` math (opacity curve: round 4). What the mini player shows as its art.
- Exact case written at each `transitionPhase` site.
- What `metrics addAlongsideAnimations:forSheetTransition:context:` adds (UIKit).

## Verified sequence (read in order from the code, Nov 11 2026)

Open, with the mini player installed and animated:
1. expand (0x1ce1b61e8): sheet flags; corner radius = 0.5 * `miniPlayerContainerSize.height`
   (field +0x58 = height of the CGSize at +0x50 in WindowProperties); `grabberTopPadding`; present.
2. present delegate (0x1ce1c1e00): new AnimationController; if the mini player view exists and
   `Presentation.isMiniPlayerInstalled` (+0x11): `sourceFrame` = mini player frame in window
   space, return. (It moves the hosting VC here ONLY when there is no mini player.)
3. UIKit `interruptibleAnimatorForTransition:` -> Apple's override adds a non-interactive block
   (0x1ce1bbe84) that:
   a. inside `UIView.performWithoutAnimation` (closure 0x1ce1c26ec) moves the ONE hosting
      controller into the presented controller (0x1ce1b57ec);
   b. if not interactive: 0x1ce1bc3c4 -> 0x1ce1b9f0c:
      `if playerStyle != .fullScreen { if isMiniPlayerInstalled {
          withTransaction(Transaction(animation: .spring(response: sheet._response,
              dampingFraction: sheet._dampingRatio))) { playerStyle = .fullScreen } }
        else { playerStyle = .fullScreen } }`
      (setter 0x1cdf35360 writes +0x12, sends `playerStyleSubject`, `withMutation`).
      `withTransaction` helper = 0x1ce1b35e4 (also sets animationFrameInterval / reasons).
4. UIKit animates the sheet frame sourceFrame -> full on the same spring.

Close: collapse end (0x1ce1b9694) loads `collapsedVC` and moves the hosting controller back
into the accessory, and writes `playerStyle`. A non-animated dismissal moves it in 0x1ce1c1d00.

Matched geometry sources/followers (verified): `ArtworkPlaceholder` = Color.clear +
`_MatchedGeometryEffect(id: geometryID, properties: .frame, anchor: .center, isSource: true)`
(0x1ce014b54); ArtworkView / VideoArtworkView follow with isSource: false.

Still inferred: the exact `transitionPhase` case written at each site; that zIndex 200 is the
mini player (by content); the mini/full fade curves (not decoded).

## Round 2 (Nov 11 2026): surface, timing, backdrop, mini player

Sheet surface (0x1ce1b6a6c, arg = mode): expand passes 0 -> sheet `_setLarge/NonLargeBackground`
clear + companion UIView at index 0 of the presented view with
`_background = _Glass(.adaptive(style: userInterfaceStyle), smoothness: 6).flexible(true)`
(resizes with the sheet, so the glass grows from the mini player). Interaction changed
(0x1ce1b782c) and collapse began (0x1ce1b8fc4) pass 1 -> the sheet's own background =
`_UIViewGlass(variant: 0, smoothness: 6)`, flexible, adaptiveStyle. Other -> removed.

Timing: every animation in the flight is the sheet spring. UIKit frame; playerStyle flip
(withTransaction); `MiniPlayerArtworkOpacityAnimation` (0x1ce014dfc -> 0x1ce014be0) also reads
`transitionSpringParametersHighSpeed:NO` and animates the art's opacity on it (keyed to the
artwork treatment). No separate durations found.

Backdrop (`BackdropConditionObserver`, 0x1cdeb648c): paused (not removed) when
playerStyle != .fullScreen ("player not expanded"), or transitionPhase is expanding(0) /
expandingAfterCancelledDismissal(1) / dismissingInteractively(3) / collapsing(4), an active
hosted-content transition, thermal pressure, full-screen video, or full-bleed art covering it.
It animates only once `expanded` (2). Phase raw values: expanding 0,
expandingAfterCancelledDismissal 1, expanded 2, dismissingInteractively 3, collapsing 4,
collapsed 5.

Mini player: gestures only in `ExpandsNowPlayingModifier` - tap expands; simultaneous
`DragGesture(minimumDistance: 50)` expands on release when translation.height < 0. No
swipe-to-skip. Transport symbols `.system(size: (h < 56) ? 19 : 26, weight: .bold)` (play)
and `(h == 56) ? 14 : 19` bold (skip) (0x1ce03665c / 0x1ce036768); frames are computed.

Dismiss grabber (`HeaderDismissButton`, zIndex 1000): borderless Button, lift hover,
"dismissalGrabber", shape filled with `Material.thin` (separate high-contrast variant), size
from the sheet's grabber metrics via WindowProperties; tap dismisses.

## Round 3 (Nov 11 2026)

- UIKit adds NOTHING alongside: `addAlongsideAnimations:forSheetTransition:context:` on the
  default sheet metrics (UIKitCore 0x185ab9b1c) is an empty method. No dimming / presenting-view
  scale for Now Playing; the flight is the sheet frame + MediaCoreUI's own SwiftUI state flips.
- Phase writes, verified (value in w0 before the 0x1ce18f6c8 log call): expand -> expanding;
  landing 0x1ce1b6ea8 -> expanded; swipe start 0x1ce1b74d0 -> dismissingInteractively;
  0x1ce1b782c -> expandingAfterCancelledDismissal (cancelled) / collapsing; 0x1ce1b7cf4 ->
  expanded (cancel finished); collapse 0x1ce1b8270, collapse began 0x1ce1b8fc4, animator block
  0x1ce1bc3c4 -> collapsing; collapse ended 0x1ce1b9694 -> collapsed.
- Accessory glass: MiniPlayerContainer.hidesBackground (0x1ce1baa98) stashes
  `container._background` and sets nil; restore (0x1ce1ba970) puts it back. Hidden from the
  sheet animator block (0x1ce1bc360), restored after the collapse (0x1ce1c2c38).
- AnimationController override order: add the non-interactive block FIRST (0x1ce1bbc78), then
  call super (0x1ce1bbc84).
- tabBarSnapshot / miniPlayerSnapshotView are only ever removed in MediaCoreUI (landing,
  0x1ce1bc718, 0x1cdeec340); nothing in MediaCoreUI creates them.

## Round 4 (Nov 16 2026): the art's opacity

Enum cases (field descriptors): `PlayerStyle` mini 0 / fullScreen 1; `PresentationStyle`
sheet 0 / morphWithArtworkTranslation 1; `DeviceMetrics.Layout` compact 0 / compactLandscape 1 /
regular 2 / regularExtended 3 (nil 4). `Presentation` (@Observable class) fields: +0x10
hasBeenPresented, +0x11 isMiniPlayerInstalled, +0x12 playerStyle, playerStyleSubject, isEnabled,
overrideIcon, primaryActionHandler.

`ArtworkView` (the follower art, body 0x1ce0106ec; fields activeArtworkPlacement,
artworkTreatment, currentItemID, layout, namespace, presentation, miniPlayerAppearance,
isBackgroundArtworkSupported, geometryID):
```
.opacity(presentation.playerStyle == .mini ? 0 : 1)                     // 0x1ce010d30..d44
.modifier(MiniPlayerArtworkOpacityAnimation(                             // helper 0x1ce011770
    playerStyle: presentation.playerStyle,
    presentationStyle: (layout in [.compact, .compactLandscape, nil]     // mask 0x13, 0x1ce010df0
                        && presentation.isMiniPlayerInstalled)           // +0x11, 0x1ce010e74
                       ? .morphWithArtworkTranslation : .sheet))
.allowsHitTesting(presentation.playerStyle == .fullScreen)               // 0x1ce011100
```
(`layout` = the field read at self+0x98, assigned by field order; the other reads are direct.)

`MiniPlayerArtworkOpacityAnimation.body` (0x1ce014be0; fields playerStyle, presentationStyle,
@Environment artworkTreatment):
```
let r = defaultSheetMetrics.transitionSpringParameters(highSpeed: false).response  // 0.3441
let fade = 0.43 * r                                    // const 0.43 at 0x1ce1fc0c8 -> 0.148 s
var delay = r - fade                                   // 0.196 s
if treatment is NowPlayingMPCVideoOutputArtworkTreatment && <its flag, 0x1cdfcc72c> { delay = 0 }
let anim = presentationStyle == .morphWithArtworkTranslation
    ? Animation.easeInOut(duration: fade).delay(playerStyle == .mini ? delay : 0)
    : nil
return content.animation(anim, value: playerStyle == .mini)  // _AnimationModifier<Bool>
```
So on iPhone with the mini player installed: OPEN fades the flying art 0 -> 1 in 0.148 s
easeInOut starting at once; CLOSE keeps it at 1 for 0.196 s, then fades 1 -> 0 in 0.148 s,
finishing at exactly r (0.344 s), while the matched-geometry frame rides the sheet spring.
In the mini state the follower art is invisible (opacity 0); what shows in the bar is the mini
player's own art (not yet decoded). With `.sheet` style (no mini player / iPad regular) there is
no animation: the opacity snaps.

`PrimaryArtworkView` (body 0x1ce013160; fields artworkTreatment, layout +0x28, playerStyle +0x29,
presentationStyle +0x2a, controller, hostedContent) applies the same
`MiniPlayerArtworkOpacityAnimation` (0x1ce013954). Its own `.opacity` (0x1ce013824) is 1 unless
the video-output helper 0x1ce012d8c returns a value (video treatment with the 0x1cdfcc72c
flag), then `mini ? 0 : 1`. A closure (0x1ce0144b0) draws an extra aspect-fit layer with
`.opacity(mini ? 1 : 0)` (0x1ce014a24), apparently the video case's mini still. Not yet
found: what the bar shows for STATIC art while the follower is at 0. Unread opacity sites:
0x1ce0101e4 (fn 0x1ce00fdec), 0x1ce0120a0 (fn 0x1ce011dd0).
