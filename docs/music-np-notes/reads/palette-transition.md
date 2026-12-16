# Palette transition (mini player to Now Playing): reads of /home/user/ghidra-out/palette (54 functions)

Source: Ghidra decompiles of Apple's iOS 27 Music.app. `unaff_x20` is Swift self. `objc_stub::FUN_1010xxxxx` are ObjC sends whose selector Ghidra did not name; their meaning below is "inferred" unless a named selector appears. Class layouts: `/home/user/ghidra-out/music-classdump.h` lines 12413-12441 (PalettePresentationInteraction) and 13081-13094 (PalettePresentationAnimationController). Doubles were decoded from their hex bit patterns.

## Summary

### 1. Is this the mini player to Now Playing transition? Yes (proven from code, not guessed)

- `TabBarController` owns the interaction: classdump line 9952 `Music.PalettePresentationInteraction ? $__lazy_storage_$_bottomPlayerPaletteInteraction;` is a field of `_TtC5Music16TabBarController : UITabBarController`.
- The interaction's `viewProvider` closure returns the `TabBarController`; `FUN_1009a3900` and `FUN_1005d066c` read `*(tabBar + TabBarController::bottomPlayerViewController)`, take its `view` (the mini player) and, in `FUN_1009a3900`, `TabBarController::bottomAccessoryContainerView`. The source frame of the transition is the mini player's frame (code under 0x1009a3900).
- `FUN_1009a3c38` (called by the tap and the pan) calls `FUN_10085d6ec`, which builds a `NowPlayingViewController` (`FUN_1006a6fe0`, writes `NowPlayingViewController::playActivityFeature`, `::initialArtworkImage` from `bottomPlayerViewController.artworkView.currentImage`, `::currentMotionData` from the mini artwork's `motionData`, `::motionArtworkManager` from `BottomPlayerViewController::motionArtworkManager`, `::nowPlaying` from `BottomPlayerViewController::nowPlaying`). It then presents it (`presentViewController:animated:completion:`, animated = 1).
- Quote (0x10085d6ec): `*(undefined8 *)(auVar22._0_8_ + _TtC5Music24NowPlayingViewController::initialArtworkImage) = uVar17;` where `uVar17` came from `__s11MusicCoreUI7ArtworkV4ViewC12currentImageSo7UIImageCSgvg(... artworkView of bottomPlayerViewController)`.
- Quote (0x1009a3c38): `objc_stub::postNotificationName_object_(IVar5, DAT_1014d3780, 0); ... objc_stub::presentViewController_animated_completion_(self_00, aBlock, 1, aBlock);` (the decompile shows the call with its x2 argument, the Now Playing view controller `self`, dropped).
- That BottomPlayerViewController is the "palette" is inferred from the class names; no function here is named "palette" other than PalettePresentation*.
- Closing: the same two classes serve dismissal (see 2). The dismissal gesture itself is not in this export.

### 2. The presentation

- Style: modal present from the `TabBarController` (the interaction's `delegate`, loaded as a weak reference and sent `presentViewController:animated:completion:`). After the call `PalettePresentationInteraction::presentedViewController` (weak) is set to the Now Playing view controller.
- Before presenting, on the Now Playing view controller (0x1009a3c38):
  - if `!UIAccessibilityPrefersCrossFadeTransitions()`: `objc_stub::FUN_10102c400(npvc)` (inferred: `setTransitioningDelegate:` with the interaction, since the Interaction is the `UIViewControllerTransitioningDelegate`; the argument is not shown). With Reduce Motion cross-fade preferred, no custom transition is installed (inferred).
  - `objc_stub::FUN_1010296a0(npvc, 2)` (inferred: `setModalPresentationStyle:` with 2 = form sheet; both page and form sheet use `UISheetPresentationController`).
  - `presentationController` (FUN_1010238e0) is cast with `swift_dynamicCastObjCClass` to `UISheetPresentationController`. So the presentation controller is Apple's sheet presentation controller. On it: three unnamed boolean setters with 1 (`FUN_1010161c0`, `FUN_101015ac0`, `FUN_101016040`; selectors unknown), then `setSourceView:` (named selector) with the mini player view (`bottomPlayerViewController.view`, or `interaction.view.superview` if that is nil).
- Transitioning delegate: `PalettePresentationInteraction` itself (adopts `UIViewControllerTransitioningDelegate`, `UIGestureRecognizerDelegate`, `UIInteraction`). It implements only `animationControllerForPresentedController:presentingController:sourceController:` and `animationControllerForDismissedController:`. There is NO `interactionControllerFor...` method here, so this class provides no interactive transition controller. Present and dismiss both return a `PalettePresentationAnimationController` (subclass of private `_UISheetAnimationController`).
- Both return nil (system default transition) when the `transitioningDelegate` (weak, `PalettePresentationTransitioning`) answers an empty participant list or when `FUN_1009a3900` finds no source frame (flag byte 1).
- Interactive or not: the controller's animator is interruptible (`interruptibleAnimatorForTransition:`). Opening is a plain animated present started by a gesture, not driven frame by frame by the finger (inferred: nothing here maps pan translation to progress).
- Opening gestures (both on `PalettePresentationInteraction.view`, added in `didMoveToView:`):
  - `UITapGestureRecognizer` (default, target `tapGestureRecognized:`): opens when `state == 3` (Ended) and `animationController == nil`.
  - `UIPanGestureRecognizer` (target `panGestureRecognized:`, `maximumNumberOfTouches = 1`, private `_setHysteresis:` 5.0): opens when `state == 1` (Began) and `animationController == nil`.
  - `gestureRecognizerShouldBegin:` for the pan (0x1009a43b8): only when `animationController == nil`; velocity from `FUN_10102f580(pan, view)` (inferred `velocityInView:`); refuses if |vy| <= 2.22e-16 or |vy| <= 0.5*|vx|; otherwise begins only when vy < 0 (upward swipe). Axis assignment of d0/d1 is inferred from register reading. Non-pan recognizer (the tap) always begins when `animationController == nil`.
- Dismissal gesture: not in this export. The interaction has no dismiss gesture. The dismissed-controller path only supplies the animation controller. The interactive drag-down close is most likely `UISheetPresentationController`'s own sheet pan (inferred), plus Now Playing's own dismiss button/observers (PLAN.md 4A). Export `_UISheetAnimationController` (UIKitCore, not in this binary) and the NPVC dismissal code to confirm.

### 3. The animation, step by step (what the code shows; much is in unexported closures)

Who animates the sheet itself: `_UISheetAnimationController` (UIKitCore) via `objc_msgSendSuper2(interruptibleAnimatorForTransition:)`, with the source frame set by `setSourceFrame:` (named selector). The Music subclass adds the mini player fade, the participant pairs and completion handling around it.

1. Source frame (0x1009a3900): `miniView.frame` converted from its superview (`bottomAccessoryContainerView` when the TabBarController provides it, else `interaction.view.superview`) into the presenting/presented view controller's `view` coordinates with `convertRect:toView:` (FUN_10101a1a0, inferred). Passed to `setSourceFrame:` on the new animation controller. `FUN_101028bc0(controller, 1)` is also sent in the dismiss path only (unknown selector, arg 1; inferred `setIsDismissing:`-like).
2. Controller init (0x1005d2220): `completionBlocks = []`, `isPrepared = false`, `interaction = self`. Two animators:
   - `basicAnimator = UIViewPropertyAnimator(duration: 0.5, timingParameters: UICubicTimingParameters())` (FUN_10101e1c0 is `initWithDuration:timingParameters:`, inferred; `UICubicTimingParameters.init` plain, so the default curve; I could not tell which).
   - `easingAnimator = MPCubicSpringAnimator(duration: 0, timingParameters: spring)` where `spring = MPCubicSpringTimingParameters(mass 3.0, stiffness 500.0, damping 1000.0, initialVelocity 0, 0)` (FUN_10101e6a0; parameter order inferred) and then `FUN_10102b9c0(spring, UICubicTimingParameters(controlPoint1: (0.1878, 0.0023), controlPoint2: (0.5399, 0.9629)))` (inferred: sets its cubic curve; the four doubles are 0x3fc809d4a000000a, 0x3f62d77320000007, 0x3fe146dc60000000, 0x3feed013a0000002). No dampingRatio or response value appears. `easingAnimator` is not used in any exported function (the closures that capture self might use it: unexported).
3. First call of `interruptibleAnimatorForTransition:` (0x1005d1a7c): if `!isPrepared`, run `FUN_1005d066c(context)`, then always `super interruptibleAnimatorForTransition:`.
4. `FUN_1005d066c` (setup):
   - `FUN_1010203c0(self)` is a Bool (inferred "is dismissing"): nonzero reads `UITransitionContextFromViewKey`, zero reads `UITransitionContextToViewKey`. So presenting = to-view (Now Playing view), dismissing = from-view (Now Playing view). Both get the Now Playing view as `IVar3`.
   - Gets the mini player view via viewProvider -> TabBarController -> `bottomPlayerViewController.view` (IVar5). If any is nil, nothing is set up.
   - Collects "participants" (objects conforming to a protocol at TargetProtocolDescriptor 0x10119b058): the context's from view controller, the to view controller, plus whatever `transitioningDelegate` returns (witness +0x10). For each participant it asks (witness +0x10) for its animated items, flattens them (`FUN_10069b394`), casts them (`FUN_1000fa6a8`) and matches pairs across participants (`FUN_1002766f4`: for each item of participant A, ask every other participant B (witness +0x10, with the context's dismiss flag) for a counterpart; if found write `counterpart+0x28 = item` and append). This is a source/destination matching scheme (mini artwork <-> Now Playing artwork, inferred; the participants' item lists are in unexported code).
   - Allocates two Swift closure contexts and installs two blocks on the animation controller via `FUN_101016d40(self, block)` and `FUN_101016d60(self, block)` (private `_UISheetAnimationController` setters; names unknown; inferred: an alongside-animations block and a second one such as completion/cleanup). Blocks are `FUN_1005d2594` (context 0x68) and `FUN_1005d2614` (context 0x20). Both are cleared to nil in `animationEnded:`.
   - Calls `super interruptibleAnimatorForTransition:`; then if `FUN_10101ffc0(context)` (inferred `isInteractive`) is false, runs `FUN_1005d1c54`.
5. `FUN_1005d1c54` (prepare items, once, guarded by `isPrepared`):
   - Calls every participant's witness +0x18 with (container, items, controller) (prepare hook).
   - `miniView.userInteractionEnabled = false` (the register used as `param_9` is the Now Playing/transition view in the caller; I could not nail which view, inferred).
   - Presenting: adds an animation block to `basicAnimator` with `addModifiedAnimations(with:animations:)` (MusicUtilities extension, UpdateReason argument 0), block `FUN_1005d2654` on the mini player view (contents unexported; inferred: fade the mini player out).
   - Dismissing: first `setAlpha:0` on the mini player view, then `addModifiedAnimations` with `FUN_1005d2734` (inferred: fade the mini player back in).
   - Appends a completion `FUN_1005d272c -> FUN_1005d26a4` (context holds the mini view) to `completionBlocks` (inferred: restore mini player alpha/interaction).
   - For each item (class instance: +0x20 view, +0x28 counterpart, +0x30 byte kind, +0x38/+0x40 closure, +0x28->+0x48 closure): kind 1 with closure: call it (item, 1, containerView); kind 1 without: `translatesAutoresizingMaskIntoConstraints = true`, `setFrame:`. Kind 0: counterpart's closure if any, else own closure (item, 0, container), else `convert bounds to container`, set frame, `addSubview:` into the container. Container = `FUN_101019a20(context)` (inferred `containerView`).
   - Sets `isPrepared = true`.
6. Timings that matter: mini player fade rides `basicAnimator` (0.5 s). The sheet's own motion (frame from the source frame to the sheet, corner radius, dimming, spring) comes from `_UISheetAnimationController`, not exported here.
7. In the present delegate step (0x10085d6ec, TabBarController side) while creating the Now Playing view controller, mini artwork motion handling: if the mini artwork has `motionData` and `allowsMotion`:
   - if the motion path is not used: `UIView.animate(withDuration: 0.2) { FUN_1006c5604 }` on the mini artwork content view (inferred: hide/show motion background).
   - if used: `containerView.clipsToBounds = true`, then `UIView.animate(withDuration: 0.35, delay: 0, options: 4, animations: FUN_1006c7a0c)` with corner radius picked by mode: 7.0 (regular horizontal size class) or 5.5 (otherwise) for the first mode group; 10.0 for the 0x4000-group when a trait/predicate holds; 10.0 for mode 0x8000; 0 otherwise. `options: 4` is `beginFromCurrentState`-ish (inferred as a raw UIViewAnimationOptions value).
8. Completion: `animationEnded(transitionCompleted:)` (0x1005d1c00 -> 0x1005d1b20) runs every block in `completionBlocks` with the Bool `completed`, empties the array, and clears the two blocks (`FUN_101029a40(self, 0)`, `FUN_101029a60(self, 0)`). A completion block appended by `FUN_1009a3558` (`FUN_1005d272c -> FUN_1009a49c4`, weak interaction) runs there; inferred to set `interaction.animationController = nil` so the gestures can start again (the gate in step 2 depends on it being nil). Present completion `FUN_1009a493c` captures the completion closure passed to `FUN_1009a3c38` (nil for gestures), the Now Playing view controller and witness table.
9. Signposts: "PresentationSetup" interval brackets the setup in `FUN_1009a3c38` (begin at entry, end before the notification); "Presentation" interval begins right after and is ended elsewhere (unexported, probably in the present completion). A `NSNotification` named `DAT_1014d3780` (lazy string, `FUN_1009a4768`) is posted (object nil) just before `presentViewController`.

### 4. Addresses to export next

Blocks and closures (the animation values live here):
`0x1005d2654`, `0x1005d2734` (mini player fade closures), `0x1005d2594` and `0x1005d245c`, `0x1005d24a4` (main alongside block and its two capture closures), `0x1005d2614` (second block), `0x1005d26a4`, `0x1005d272c`, `0x1005d2780` (thunk), `0x1009a493c` (present completion), `0x1009a49c4` (clears animationController), `0x1009a4768` (notification name), `0x1009a31d8` (signpost lazy), `0x1006c7a0c` and `0x1006c5604` (mini motion artwork animations), `0x1006a6fe0` (NowPlayingViewController init), `0x1006c0270`.
Helpers: `0x1009a2f20`, `0x1008596b8` (array helpers; low priority), `0x10002d600` (exported in np), `0x100782cfc`.
The decisive piece: the Now Playing view controller's own transition work and the dismissal: PLAN.md 4A list (`0x10062e090`, `0x1006c8034`, `0x1006c8000/8008/8010`, `0x1006c806c..808c`, `0x1006bd460`), and the participant protocol implementations (the witness functions of TargetProtocolDescriptor `0x10119b058`; find via conformance `PTR_PTR_10133b410` and `PalettePresentationTransitioning`'s `witness +0x10/+0x18`; the TabBarController methods for `PalettePresentationTransitioning`, `PalettePresentationInteractionDelegate` and `PaletteInteractionViewProvider`, including whatever supplies `bottomAccessoryContainerView`).
Selector stubs to name (resolve these in Ghidra to get real selectors): `FUN_101016d40`, `FUN_101016d60`, `FUN_1010203c0`, `FUN_10101ffc0`, `FUN_1010300c0`, `FUN_101030000`, `FUN_101029a40`, `FUN_101029a60`, `FUN_101028bc0`, `FUN_10102c400`, `FUN_1010296a0`, `FUN_1010238e0`, `FUN_1010161c0`, `FUN_101015ac0`, `FUN_101016040`, `FUN_10102f580`, `FUN_10101a1a0`, `FUN_101019a20`, `FUN_10101a140`, `FUN_10101e1c0`, `FUN_10101e6a0`, `FUN_10101dec0`, `FUN_10102b9c0`, `FUN_1010175c0`.
Outside this binary (UIKitCore / MediaPlayer, need their own dump): `_UISheetAnimationController` (the real sheet motion: frame, corner radius, spring, dim), `UISheetPresentationController` private setters, `MPCubicSpringAnimator`, `MPCubicSpringTimingParameters`, and `UIViewPropertyAnimator.addModifiedAnimations(with:animations:)` (MusicUtilities, mangled `_$sSo22UIViewPropertyAnimatorC14MusicUtilitiesE21addModifiedAnimations4with10animationsyAbCE12UpdateReasonO_yyctF`).

## Per-function notes

### 0x10005bef4 PalettePresentationInteraction::init
- Does: forwards to FUN_10005bcf0.
### 0x10005bcf0 (FUN_10005bcf0) init body
- Does: initializes the stored fields and builds both gesture recognizers.
- Fields: lazy signposts (setup, presentation) = nil; `delegate`, `transitioningDelegate`, `presentedViewController` weak nil; `view` nil; `viewProvider` 5 words 0; `isEnabled = 1`; `tapGestureRecognizer`, `panGestureRecognizer`; `animationController = nil`.
- Calls: `UITapGestureRecognizer init`, `UIPanGestureRecognizer init`, `NSObject init`, `addTarget:action:` ("tapGestureRecognized:", "panGestureRecognized:"), `setDelegate:` (self) on both, `setMaximumNumberOfTouches:` 1, `_setHysteresis:`.
- Values: pan hysteresis 5.0 (0x4014000000000000), max touches 1.
- Unsure: nothing.
### 0x10005b814 type-metadata accessor (singleton metadata for class descriptor 0x10119b110). 
### 0x10007b94c view getter; 0x1009a3454 setView: plain field store (`view` field).
### 0x10007c0c8 willMoveToView: -> FUN_10007c388 (0x10007c388)
- Does: if the old view exists and the new view is not the same object, removes the tap and pan recognizers from the old view.
- Calls: `removeGestureRecognizer:` twice, FUN_100005e48 (UIView class metadata), NSObject `==`.
### 0x10007c460 didMoveToView: -> FUN_10007c4e0 (0x10007c4e0)
- Does: stores the new view in `view` (when changed) and adds the tap and pan recognizers to it. With nil it clears `view`.
- Calls: `addGestureRecognizer:` twice.
- Unsure: the decompile shows receiver 0 for the first add (register elision); both recognizers are added to the new view (inferred).
### 0x1009a3b40 tapGestureRecognized:
- Does: `if state == 3 && animationController == nil { FUN_1009a3c38(nil,nil) }`.
### 0x1009a3bbc panGestureRecognized:
- Does: `if state == 1 && animationController == nil { FUN_1009a3c38(nil,nil) }`.
### 0x1009a44d4 gestureRecognizerShouldBegin: -> FUN_1009a43b8 (0x1009a43b8)
- Does: see Summary 2. Fields: `panGestureRecognizer`, `animationController`. Values: 2.220446049250313e-16 epsilon, 0.5 factor. Unsure: which velocity component is which (inferred y vs x, upward only).
### 0x1009a3c38 FUN_1009a3c38 (the opener)
- Does: starts the "PresentationSetup" signpost; loads `delegate` (TabBarController); calls FUN_10085d6ec to get the Now Playing view controller; unless Reduce Motion cross-fade is preferred sets the (inferred) transitioning delegate; sets modal style 2; configures the `UISheetPresentationController` (three booleans, `setSourceView:` = mini player view, falling back to `view.superview`); ends the setup signpost; begins the "Presentation" signpost; posts notification `DAT_1014d3780`; builds the completion block `FUN_1009a493c` and calls `presentViewController:animated:completion:` with animated = 1 on the delegate; assigns `presentedViewController` weak.
- Fields: `delegate`, `viewProvider`, `view`, `presentedViewController`; `TabBarController::bottomPlayerViewController`.
- Values: style 2, animated 1, three setters with 1.
- Unsure: selectors of the unnamed setters.
### 0x10085d6ec FUN_10085d6ec (build Now Playing view controller; TabBarController method, inferred from `unaff_x20 + TabBarController::bottomPlayerViewController`)
- Does: checks the window scene is foreground-active (activationState 0) to size from `view.bounds`, builds the `NowPlayingViewController` (FUN_1006a6fe0), sets `PlayActivityData` with the feature, copies initial artwork image, motion data, motionArtworkManager and nowPlaying from the mini player, then the motion artwork animations in Summary 3 step 7. Returns (Now Playing VC, witness table 0x101331258).
- Values: 0.2 s, 0.35 s, delay 0, options 4, corner radii 7.0 / 5.5 / 10.0 / 0. Unsure: FUN_1006c7a0c and FUN_1006c5604 bodies; the mode bit tests (`mode >> 14`, 0x8000, 0x101 mask) are not decoded.
### 0x1009a4524 animationControllerForPresentedController:presentingController:sourceController: -> FUN_1009a47d8 (0x1009a47d8)
- Does: loads `transitioningDelegate`; asks it for its participants (witness +0x10); if the list is empty or no source frame exists, returns nil. Otherwise allocs `PalettePresentationAnimationController` (class from FUN_1005d1a58 = 0x1013fdf28), runs its init body FUN_1005d2220, `setSourceFrame:`, and FUN_1009a3558 to register the controller and its completion.
### 0x1009a4708 animationControllerForDismissedController: -> FUN_1009a45ac (0x1009a45ac)
- Does: same as above, but the source frame is computed relative to `presentedController.presentingViewController` (nil -> returns nil) and `FUN_101028bc0(controller, 1)` is sent before `setSourceFrame:` (inferred: marks dismissal).
### 0x1009a3900 FUN_1009a3900 (source frame)
- Does: returns CGRect + "none" byte. Branch A (viewProvider set, bottom player view exists): `bottomAccessoryContainerView convertRect:(miniView.frame) toView: otherVC.view`. Branch B: `interaction.view.superview convertRect: view.frame toView: otherVC.view`. None if no view/superview.
### 0x1009a3558 FUN_1009a3558
- Does: `interaction.animationController = controller`; appends a completion (`FUN_1005d272c`, context holds weak interaction via FUN_1009a49c4) to the controller's `completionBlocks`.
### 0x1005d1988 init: unimplemented initializer trap. 0x1005d19ec .cxx_destruct: releases `completionBlocks`.
### 0x1005d1a7c interruptibleAnimatorForTransition:
- Does: described in Summary 3 step 3. Fields: `isPrepared`. Calls: FUN_1005d066c, super.
### 0x1005d1a58 FUN_1005d1a58: returns the superclass pointer 0x1013fdf28 (`_UISheetAnimationController`, inferred) for `objc_msgSendSuper2`.
### 0x1005d1c00 animationEnded: -> FUN_1005d1b20 (0x1005d1b20): see Summary 3 step 8.
### 0x1005d2220 FUN_1005d2220 (controller init body)
- Does and Values: Summary 3 step 2. Fields: `completionBlocks`, `isPrepared`, `interaction`, `basicAnimator`, `easingAnimator`.
### 0x1005d066c FUN_1005d066c and 0x1005d1c54 FUN_1005d1c54: Summary 3 steps 4-5.
- Unsure: argument registers of FUN_1005d1c54 (Ghidra shows 11 parameters; the call passes 7), so `param_9`/`param_10` identities are inferred (mini player view for `param_10`).
### 0x1000fa6a8 FUN_1000fa6a8: maps the participant array through `swift_dynamicCast` to a second existential type.
### 0x1002766f4 FUN_1002766f4: pair matcher described in Summary 3 step 4.
### 0x10069b394 FUN_10069b394: array append (`swift_arrayInitWithCopy`).
### 0x10085a888, 0x1000f5e60, 0x1000b93a0, 0x100005760, 0x100005e48, 0x100006338, 0x10000803c, 0x100008748, 0x10000ab18, 0x100068cb4, 0x100112ac4, 0x100033874, 0x1005d2384, 0x1005d23ec
- Helpers: array grow; value-witness destroy; weak destroy; type metadata by mangled name; ObjC class metadata; Signpost metadata; existential copy/destroy/project; retain-if-nonnull; viewProvider copy-out (`1005d2384`) and destroy (`1005d23ec`). No behavior of the transition.
### 0x1009a31a8 / 0x1009a31c0 / 0x1000078b4 / 0x100021884 / 0x10000793c
- Signpost helpers: lazy signposts named "PresentationSetup" (0x11 chars) and "Presentation" (0xc chars) through FUN_1009a31d8 (unexported); `Signpost.begin(dso:)`, `.end(dso:)` with the os_signpost type values.
### 0x1009a42ac PalettePresentationInteraction::.cxx_destruct: destroys signposts, `delegate`, `transitioningDelegate`, `presentedViewController`, `viewProvider`.
