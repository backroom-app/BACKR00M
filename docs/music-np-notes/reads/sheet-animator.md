# Sheet animator (P2): UIKitCore `_UISheetAnimationController` and Music's sheet setup, iOS 27.0.1

Read from the iOS 27.0.1 shared cache (UIKitCore) and Music.app's stubs with `ipsw`. Ported in `Backroom/Views/MusicNP/MusicNPPalettePresentation.swift`.

## Exact values

| What | Value | Where |
|---|---|---|
| `transitionDuration:` | 0.4 s: `__UISheetTransitionDuration` -> `_UISheetPresentationMetrics.transitionDuration` -> `+[UITransitionView defaultDurationForTransition:8]` (table at 0x1866144d8, entry 8 = 0x3fd999999999999a) | 0x18559112c, 0x1850a6628, 0x1850a6668, 0x184dafcbc |
| Timing curve | `[[UISpringTimingParameters alloc] initWithParameters:metrics.transitionSpringParametersHighSpeed:NO initialVelocity:(0,0)]`, built once | `__UISheetTransitionTimingCurve` 0x1850a6678, block invoke 0x1853a371c |
| Spring (normal) | `_UISpringParameters parametersWithDampingRatio:1.0 response:0.3441442326` (response double at 0x1866120a0 = 0x3fd606758807efe5). As mass 1: stiffness 333.333, damping 36.5148 | `-[_UISheetPresentationMetrics transitionSpringParametersHighSpeed:]` 0x185ab998c, block 0x185ab9a04 |
| Spring (high speed) | damping ratio 0.8 (0x3fe999999999999a at 0x18660a8e0), same response | same block |
| Internal prefs that can override | `SheetDampingRatio`, `SheetResponse`, `SheetHighSpeedDampingRatio` (defaults above) | strings 0x1867473c9 / db / e9 |
| Frame rate during the non-interactive animation | `_modifyAnimationsWithPreferredFrameRateRange:(80, 120, 120) updateReason:0x23` | block_invoke_3 0x185591838 |
| Initial state | `sourceFrame` and `interactiveFrame` = CGRectNull, `isInInitialLayout` = YES, metrics = `_UIFallbackSheetMetrics()` | `init` 0x185590ec8 |

## Animator steps (`interruptibleAnimatorForTransition:` 0x185591130)

1. Reuse `propertyAnimator` if set; else `UIViewPropertyAnimator(duration: 0.4, timingParameters: curve)`.
2. `forwardView` = to-view when forward, else from-view. `forwardViewFullFrame` = `finalFrameForViewController:(toVC)` when forward, else `initialFrameForViewController:(fromVC)`.
3. With a `sourceView`: if `sourceFrame` is null it becomes `sourceView.bounds`; it is converted to the presented view and offset by `frameOfPresentedViewInContainerView`. Still null: `defaultSourceFrameProvider` (else full frame).
4. To-view: `_setFrameIgnoringLayerTransform:` final frame, added to the container. Then `performWithoutAnimation { layoutTransitionViews; forwardView.layoutIfNeeded }`, `isInInitialLayout = NO`, `metrics addAlongsideAnimations:...` (empty in the fallback metrics, 0x185ab9b1c).
5. Interactive: one animation block that only sets the container's background (clear when nil). Not interactive: one block, at 80-120 fps, that runs `layoutTransitionViews`, `runNoninteractiveAnimationsIfPossible` (calls every block added with `addNoninteractiveAnimations:`, adds every `addNoninteractiveCompletion:` to the animator) and `forwardView.layoutIfNeeded`.
6. Completion: `completeTransition(!transitionWasCancelled)`. `animateTransition:` just starts it.

`layoutTransitionViews` (0x185591a14): frame = `interactiveFrame` if set, else full frame. Use `sourceFrame` (only when `interactiveFrame` is null) when forward and not interactive and (cancelled or initial layout), or when reversed and not interactive, not cancelled and not initial layout.

## Music's setup (stubs resolved in Music.app)

- 0x1009a3c38: `setTransitioningDelegate:` (0x10102c400; skipped when cross-fade transitions are preferred), `setModalPresentationStyle:2` (0x1010296a0, form sheet), then on the `UISheetPresentationController`: `_setWantsFullScreen:YES` (0x1010161c0), `_setAllowsInteractiveDismissWhenFullScreen:YES` (0x101015ac0), `_setShouldDismissWhenTappedOutside:YES` (0x101016040), `setSourceView:` mini player.
- Music's two blocks go through `addNoninteractiveAnimations:` (0x101016d40) and `addNoninteractiveCompletion:` (0x101016d60), so the mini player fade (0.5 s, `UICubicTimingParameters()`) runs only in non-interactive transitions.
- Dismissal controller: same class with `setIsReversed:YES` (0x101028bc0). Source frame (0x1009a3900): the mini player's `frame` converted from the bottom accessory container to the presenting controller's view.

## Still guessed

- The mini player fade target (alpha 0 forward, 1 back); the code shows only the restore to 1.0.
- `initWithParameters:` turned into mass 1 / stiffness / damping; whether UIKit then uses 0.4 s or the spring's own settle time is not read.
- The three private sheet flags are set through key-value coding when the sheet answers to them; no public equivalent.
- Interactive drag-down: Apple's sheet feeds `interactiveFrame` to its own controller; a public animator gets none, so the port also animates the frame in the interactive block so a scrubbed transition still moves the view. Whether UIKit's sheet drives a custom animator interactively at all is unverified (needs a phone).
- Frame-rate range (80-120) has no public UIKit call; not applied.
- Artwork handoff (0x10085d6ec): which radius is used (the leftover d0 vs the mode table) and the bodies of 0x1006c5604 / 0x1006c7a0c; the port uses the mode table and fades the keyframe to alpha 1.
