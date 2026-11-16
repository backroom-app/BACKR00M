// Literal port of MediaCoreUI/NowPlayingViewController.swift (iOS 27.0.1, 24A446). PARTIAL: see UNREAD markers.
// NOT IN THE BUILD TARGET YET.
//
// Depends on (other files): NowPlayingViewModel (+ .Presentation, .BackgroundArtwork.Snapshotter), WindowProperties,
//   NowPlayingController, NowPlayingViewControllerDelegate, UIWindowSceneProviding, VideoPlayerDelegate,
//   MotionViewDisplayState (GeometryTrackingView of another file, 0x1ce23ba14), ExpandedViewController's ObservableObject routeObserver.
//
// FILE MEMBERSHIP (reasoning)
// - Type descriptors for this file sit contiguously in __constg_swiftt, 0x1ce24c254..0x1ce24c9a4, in this order:
//   NowPlayingViewController 0x1ce24c254, AnimationController 0x1ce24c570, PassthroughView 0x1ce24c5d4,
//   GeometryTrackingView 0x1ce24c640, NowPlayingViewControllerProxy 0x1ce24c67c, CollapsedTabAccessoryViewController 0x1ce24c728,
//   MiniPlayerContainer 0x1ce24c7b0, ExpandedViewController 0x1ce24c7f4, ContentViewController 0x1ce24c838,
//   SheetUIStyle 0x1ce24c8ec, DeferredMiniPlayerChange 0x1ce24c968, DeferredMiniPlayerChange.Kind 0x1ce24c9a4.
//   The file-private ones share one anonymous parent context (0x1ce24c5cc/638/720/7ec/830/8cc/948 are per-decl anonymous contexts).
//   => NowPlayingViewControllerProxy IS in this file (descriptor between GeometryTrackingView and CollapsedTab...).
// - Code: ObjC method imps of the private classes sit at 0x1ce1bd540 (PassthroughView.initWithCoder:) .. 0x1ce1bff58
//   (ContentViewController .cxx_destruct); NowPlayingViewController/AnimationController/Proxy closures follow to ~0x1ce1c2560.
//   Code before 0x1ce1bd540 (0x1ce1bc360..0x1ce1bd4b0: "Take Background Snapshot" async, snapshotter) has no file-name
//   reference; it is probably this file too (NowPlayingViewController: Snapshotter conformance) but is UNREAD.
// - BackdropView 0x1ce24b0b4 / GradientView 0x1ce24b1a0 / VideoOverlayView 0x1ce24b21c have descriptors in a different
//   run (before NowPlayingViewModel.Backdrop 0x1ce24b2d8): they probably belong to ANOTHER file (NowPlayingViewController+Backdrop?).
//   NOT PORTED here.
import SwiftUI
import UIKit

extension MCUI {
    // MARK: - PassthroughView (file-private) 0x1ce24c5d4, ObjC class _TtC11MediaCoreUIP33_0349...15PassthroughView : UIView
    // ivars (ObjC order): onWindowReceived (+0xd60 slot), onWindowChanged (+0xd68 slot). Field types from the field descriptor.
    fileprivate final class PassthroughView: UIView {
        // setter 0x1ce1bd468: store new value (releasing old), then if self.window != nil call the stored closure.
        var onWindowReceived: (() -> Void)? {                       // field 0
            didSet {
                if window != nil { onWindowReceived?() }            // 0x1ce1bd4b0..0x1ce1bd4e0
            }
        }
        var onWindowChanged: ((UIWindow?) -> Void)?                 // field 1
        // initWithFrame: 0x1cdeec620 (shared helper outside this file's run) UNREAD
        // initWithCoder: 0x1ce1bd540 -> assertionFailure("init(coder:) has not been implemented"), line 0x4ab, file MediaCoreUI/NowPlayingViewController.swift
        // .cxx_destruct 0x1ce1bd814: releases the two closures (compiler generated)

        // didMoveToWindow 0x1ce1bd5bc (thunk 0x1ce1bd6b8)
        override func didMoveToWindow() {
            super.didMoveToWindow()                                 // 0x1ce1bd5f0
            if window != nil {                                      // 0x1ce1bd5f8
                onWindowReceived?()                                 // 0x1ce1bd618..0x1ce1bd634
                onWindowReceived = nil                              // 0x1ce1bd650 (setter 0x1ce1bd468 with nil)
            }
            onWindowChanged?(window)                                // 0x1ce1bd660..0x1ce1bd690
        }

        // hitTest:withEvent: 0x1ce1bd700
        override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
            if mcuiViewIgnoresTouchEvents(self) { return nil }      // 0x1ce1bd738 _UIViewIgnoresTouchEvents(self) != 0 -> nil
            let hit = super.hitTest(point, with: event)             // 0x1ce1bd770
            guard let hit else { return nil }                       // 0x1ce1bd780
            if hit == self { return nil }                           // 0x1ce1bd7a8 NSObject ==  -> nil
            return hit
        }
    }
}

extension MCUI {
    // MARK: - GeometryTrackingView (file-private) 0x1ce24c640, ObjC class ..._0349...20GeometryTrackingView : UIView
    // (distinct from the other file's GeometryTrackingView 0x1ce23ba14)
    // field: onGeometryChanged: ySo6UIViewCScMYcc = @MainActor (UIView) -> Void, stored at slot +0xd78
    // initWithFrame: 0x1ce1bd9d4 -> _swift_stdlib_reportUnimplementedInitializer("MediaCoreUI.GeometryTrackingView", "init(frame:)")
    // initWithCoder: 0x1ce1bd868 -> assertionFailure, line 0x4cd; .cxx_destruct 0x1ce1bda04
    fileprivate final class GeometryTrackingView: UIView {
        // // Swift init(onGeometryChanged:) UNREAD (not in the ObjC method list)
        // let onGeometryChanged: @MainActor (UIView) -> Void   // non-optional; set by the UNREAD Swift init, so these members stay comments
        // override func safeAreaInsetsDidChange() {                   // 0x1ce1bd8c4 (shared thunk 0x1ce1bd8dc)
        // super.safeAreaInsetsDidChange()                         // 0x1ce1bd918
        // onGeometryChanged(self)                                 // 0x1ce1bd934
        // }
        // override func layoutSubviews() {                            // 0x1ce1bd8d0
        // super.layoutSubviews()                                  // 0x1ce1bd918
        // onGeometryChanged(self)                                 // 0x1ce1bd934
        // }
        // override func didMoveToWindow() {                           // 0x1ce1bd950
        // super.didMoveToWindow()                                 // 0x1ce1bd988
        // if window != nil { onGeometryChanged(self) }            // 0x1ce1bd990..0x1ce1bd9bc
        // }
    }
}

extension MCUI {
    // MARK: - ContentViewController (file-private) 0x1ce24c838 : UIViewController
    // fields: windowProperties:<WindowProperties?>, isActive:Bool, contentView:UIView?, backdropView:UIView?
    fileprivate class ContentViewController: UIViewController {
        // windowProperties (type name unresolved in field descriptor) / isActive (Swift init + initial value) UNREAD
        var contentView: UIView? {                                  // field 2, slot +0xe30, didSet 0x1ce1bfa5c
            didSet {
                oldValue?.removeFromSuperview()                     // 0x1ce1bfa70
                if let contentView { view.addSubview(contentView) } // 0x1ce1bfa7c..0x1ce1bfaa8
            }
        }
        var backdropView: UIView? {                                 // field 3, slot +0xe38, didSet 0x1ce1bdf84
            didSet {
                oldValue?.removeFromSuperview()                     // 0x1ce1bdfbc
                if let backdropView { view.addSubview(backdropView) } // 0x1ce1bdfc0..0x1ce1bdfec
            }
        }
        // initWithNibName:bundle: 0x1ce1bfecc -> reportUnimplementedInitializer("MediaCoreUI.ContentViewController", "init(nibName:bundle:)")
        // initWithCoder: 0x1ce1bfae8 -> assertionFailure("init(coder:) has not been implemented")
        // viewWillTransitionToSize:withTransitionCoordinator: 0x1ce1bfb68 (Observation registrar mutation of windowProperties) UNREAD
        // .cxx_destruct 0x1ce1bff58
    }

    // MARK: - CollapsedTabAccessoryViewController (file-private) 0x1ce24c728 : ContentViewController
    // fields: miniPlayerContainer:MiniPlayerContainer, presentationViewModel:(weak ?)
    fileprivate final class CollapsedTabAccessoryViewController: ContentViewController {
        // miniPlayerContainer / presentationViewModel (weak slots +0xd88/+0xd90) initial values UNREAD
        // loadView 0x1ce1bde84
        override func loadView() {
            view = MiniPlayerContainer()                            // 0x1ce1bdea4 allocWithZone, 0x1ce1bdebc init, 0x1ce1bdecc setView:
        }
        // .cxx_destruct 0x1ce1bdf38
    }

    // MARK: - CollapsedTabAccessoryViewController.MiniPlayerContainer 0x1ce24c7b0 : UIView
    // fields: windowProperties(weak), hidesBackground:Bool, stashedBackground:(any ...)?, isActive:Bool, tabController:UITabBarController?(weak),
    //         subscriptions:Set<AnyCancellable>, isInstalling:Bool, resetIsInstallingTask:Task<Void,?>?, contentView:UIView?
    fileprivate final class MiniPlayerContainer: UIView {
        // size clamp 0x1ce1be0dc (leaf; called from systemLayoutSizeFitting per agent report, caller not re-read):
        //   width += (width <= 374 ? -32 : width <= 726 ? -40 : -68); width = min(width, 690); if width <= 400 { width = 400 }
        //   height = min(height, 64)
        // initWithFrame: 0x1ce1be570 -> reportUnimplementedInitializer("MediaCoreUI.MiniPlayerContainer", "init(frame:)")
        // initWithCoder: 0x1ce1be02c UNREAD (calls 0x1ce1c2560 field initializer)
        // layoutSubviews 0x1cdeb1434, didMoveToWindow 0x1cdeb174c, systemLayoutSizeFitting 0x1ce1be0dc, sizeThatFits 0x1ce1c331c UNREAD
        // other fields UNREAD (types/initial values)
        var contentView: UIView? {                                  // slot +0xdd8, didSet 0x1ce1bddd4
            didSet {
                if let oldValue, oldValue.isDescendant(of: self) {  // 0x1ce1bde10
                    oldValue.removeFromSuperview()                  // 0x1ce1bde1c
                }
                if let contentView {                                // 0x1ce1bde20
                    contentView._clearSafeAreaInsets()              // 0x1ce1bde30 (private UIView method)
                    addSubview(contentView)                         // 0x1ce1bde3c
                }
            }
        }
    }

    // MARK: - ExpandedViewController (file-private) 0x1ce24c7f4 : ContentViewController
    // fields: lastSeenBounds:CGRect, subscriptions:Set<AnyCancellable>, onCollapseBegan:((Bool)->Void)?, onCollapseEnded:((Bool)->Void)?,
    //         $__lazy_storage_$_sheetGlass:_UIViewGlass?, $__lazy_storage_$_companionGlassView:UIView?
    fileprivate final class ExpandedViewController: ContentViewController {
        // lastSeenBounds, subscriptions, sheetGlass, companionGlassView: initial values / users UNREAD
        var onCollapseBegan: ((Bool) -> Void)?                      // field 2 (slot +0xdf8)
        var onCollapseEnded: ((Bool) -> Void)?                      // field 3 (slot +0xe00)

        // viewDidLoad 0x1ce1bf194 UNREAD (registers observations, glass views)

        // viewDidLayoutSubviews 0x1ce1bf650 (thunk) -> body 0x1ce1bf1dc. Read so far, NOT emitted as code (rest UNREAD):
        //   super.viewDidLayoutSubviews() 0x1ce1bf224; helper 0x1ce1bf4b8 (uses view.window) 0x1ce1bf228;
        //   if !CGRectEqualToRect(lastSeenBounds[slot +0xde8], view.bounds) 0x1ce1bf290 { backdropView?.frame = view.bounds } 0x1ce1bf2a0..0x1ce1bf2f4;
        //   then reads view.bounds, an Observation access (keypath 0x1ce217b80) of a double on windowProperties (slot +0xe20, +0x258) vs view.safeAreaInsets.top
        //   0x1ce1bf3b4..0x1ce1bf3e0 and a withMutation path: UNREAD 0x1ce1bf3e4..0x1ce1bf4b8

        // viewWillDisappear: 0x1ce1bf698 -> shared 0x1ce1bf6c0 with slot onCollapseBegan
        override func viewWillDisappear(_ animated: Bool) {
            super.viewWillDisappear(animated)                       // 0x1ce1bf70c
            if isBeingDismissed { onCollapseBegan?(animated) }      // 0x1ce1bf714..0x1ce1bf744
        }
        // viewDidDisappear: 0x1ce1bf6ac -> same body with slot onCollapseEnded
        override func viewDidDisappear(_ animated: Bool) {
            super.viewDidDisappear(animated)
            if isBeingDismissed { onCollapseEnded?(animated) }
        }
        // preferredStatusBarStyle 0x1ce1be63c: traitCollection.accessibilityContrast != 1(.high) ? 1(.lightContent) : 0(.default)
        override var preferredStatusBarStyle: UIStatusBarStyle {
            traitCollection.accessibilityContrast != .high ? .lightContent : .default   // 0x1ce1be658..0x1ce1be67c (cmp #1, cset ne)
        }
    }
}

extension MCUI {
    // MARK: - NowPlayingViewController.AnimationController 0x1ce24c570 : _UISheetAnimationController
    // Superclass read from the class descriptor (+0x14 -> mangled "So27_UISheetAnimationControllerC").
    // fields: nowPlayingVC:weak NowPlayingViewController?, completionBlocks:[(Bool)->Void], isPrepared:Bool (slot +0xcd8)
    // NOT declared yet as a Swift type: NowPlayingViewController (this file) must exist first, see the UNREAD note below.
    // init() 0x1ce1c2530 -> reportUnimplementedInitializer("MediaCoreUI.AnimationController", "init()")
    // init(coder:) 0x1ce1c1b78 is NowPlayingViewController's (assertionFailure line 0xfa), not AnimationController's.
    // interruptibleAnimatorForTransition: 0x1ce1bbc4c:
    //     prepare(using: ctx)                       // 0x1ce1bbc78 -> 0x1ce1bbcbc
    //     return super.interruptibleAnimator(using: ctx)   // 0x1ce1bbc90 objc_msgSendSuper2
    // prepare 0x1ce1bbcbc:
    //     guard !isPrepared else { return }         // 0x1ce1bbd14 ldrb [self,#slot cd8]; tbnz
    //     weak-box(self) 0x1ce1bbd38; box(nowPlayingVC-generic payload [0x50],[0x58]) 0x1ce1bbd5c; block invoke 0x1ce1c264c (UNREAD)
    //     addNoninteractiveAnimations(block)        // 0x1ce1bbdf0 (_UISheetAnimationController method)
    //     isPrepared = true                         // 0x1ce1bbdfc
    //
    // ANIMATION BLOCK 0x1ce1bbe84(ctx: UIViewControllerContextTransitioning) -- READ in full (the block body itself; the closures it
    // calls are listed below). Block is the one handed to addNoninteractiveAnimations by prepare 0x1ce1bbcbc.
    //   guard let vc = self.nowPlayingVC (weak slot +0x10, swift_beginAccess 0x1ce1bbec4, weakLoadStrong 0x1ce1bbecc)
    //       else { return }                                                                  // 0x1ce1bbed4 -> 0x1ce1bc074 -> 0x1ce1bc308
    //   let view: UIView = vc.<slot +0xcc8>                       // 0x1ce1bbed8..0x1ce1bbee4 (retained, used non-optional)
    //   let reversed: Bool = vc.isReversed                        // 0x1ce1bbef0 msgSend isReversed on vc (as annotated; receiver = x22 = vc)
    //   var other: NowPlayingViewController? = nil                // x24
    //   if !reversed {                                            // 0x1ce1bbefc tbnz
    //       if let fromVC = ctx.viewControllerForKey(<global key @0x1e0160a20 deref>) {      // 0x1ce1bbf10 (key: from/to UNCONFIRMED)
    //           if let npvc = fromVC as? NowPlayingViewController<generic metadata 0x1cdeee0bc(0)> {   // 0x1ce1bbf28..0x1ce1bbf38
    //               if isMiniPlayerInstalled(npvc) /* 0x1ce1ba620 */ {                        // 0x1ce1bbf40
    //                   other = npvc
    //                   UIView.performWithoutAnimation { closure 0x1ce1c26ec(view, npvc) }   // 0x1ce1bbf50..0x1ce1bc02c, file line 0x414 col 0x38
    //               } else {
    //                   npvc.view?._setViewDelegateContentOverlayInsetsAreClean(false)        // 0x1ce1bc080..0x1ce1bc09c (private)
    //               }
    //           }
    //       }
    //   }
    //   if !ctx.isInteractive {                                   // 0x1ce1bc0bc msgSend isInteractive, tbnz skips
    //       <helper 0x1ce1ba13c>(!reversed)                       // 0x1ce1bc0c4 (eor w19,#1) -- UNREAD
    //   }
    //   UIView.performWithoutAnimation { closure 0x1ce1c2658(view) }               // 0x1ce1bc0cc..0x1ce1bc1a0, file line 0x438 col 0x30
    //   UIView.performWithoutAnimation { closure 0x1ce1c26a0(reversed, ctx, view) } // 0x1ce1bc1d8..0x1ce1bc2a4, file line 0x43f col 0x30
    //   (all three blocks go through thunk 0x1ce1b3b44 / 0x1ce1c3310; the rest is retain/release cleanup, ret 0x1ce1bc33c)
    //   NO property is set directly in this block body: all view mutation is inside the 3 closures + helper 0x1ce1ba13c (below: UNREAD).
    // CORRECTION: the object at vc.<slot +0xcc8> (call it `host`) is NOT a UIView: closures treat it as a UIViewController-like object
    //   with ivars at GOT 0x1e790e898 (child VC A), 0x1e790e888 (B), 0x1e790e880, 0x1e790e8a0; read below.
    // closure 0x1ce1c26ec = wrapper: loads (host, npvc) from its box (+0x10,+0x18), tail-calls 0x1ce1b57ec(self: host, arg: npvc):
    //   0x1ce1b57ec READ (ivar offsets are GOT-indirect, unresolved; A=[0x1e790e898] B=[0x1e790e888] C=[0x1e790e880] D=[0x1e790e8a0]):
    //     guard let a = host.A else { trap 0x1ce1b5a88 }
    //     if a.parentViewController != nil { a.willMove(toParent: nil); a.removeFromParent() }          // 0x1ce1b5824..0x1ce1b5858
    //     if let b = host.B {                                                                             // 0x1ce1b5874
    //         let src = (npvc == (cast-class-metadata 0x1cdeee0bc(0) value) /* NSObject == */ ) ? host.C : host.B   // 0x1ce1b5894..0x1ce1b58b8, branch semantics UNCONFIRMED
    //         call src's protocol-witness method [vtable/witness +0x78](false) ; then swap: tmp = ret.<slot e30>; ret.<slot e30> = nil;
    //         call [+0xa0](tmp)                                                                            // 0x1ce1b58cc..0x1ce1b5950
    //     }
    //     helper 0x1ce1bdf84(host.D)  (twice, 0x1ce1b5900 and 0x1ce1b597c)
    //     old = npvc.<slot e30>; npvc.<slot e30> = a.view; call npvc.[witness +0xa0](old)                  // 0x1ce1b599c..0x1ce1b59e0
    //     if host.B === npvc { host.A.addChild(npvc); host.A.didMove(toParent: npvc) }                     // 0x1ce1b59ec..0x1ce1b5a30
    //     npvc.[witness +0x78](true)                                                                       // 0x1ce1b5a58..0x1ce1b5a68
    //   NOT ported as code: ivars + witness calls unresolved (needs NowPlayingViewController field layout).
    // closure 0x1ce1c2658 (block 2) = tail call 0x1ce1bc350(host) READ (host = the NowPlayingViewController-like object, ivar names unresolved):
    //     guard let x = host.<ivar [0x1e790e880]> else { trap }                      // 0x1ce1bc358..0x1ce1bc35c
    //     let m = x.<slot [0x1e6368d88]>   (a weak/strong object; same +0xd88 slot noted at line ~112 'miniPlayerContainer/presentationViewModel')  // 0x1ce1bc378..0x1ce1bc384
    //     <helper 0x1ce1baa98>(self: m, isMiniPlayerInstalled(host) /*0x1ce1ba620*/ & 1)   // 0x1ce1bc38c..0x1ce1bc398 -- helper UNREAD
    //     return m (released)
    // closure 0x1ce1c26a0 (block 3) = tail call 0x1ce1bc3c4(reversed: Bool, ctx, view) READ (3rd arg x2 is `view`/host object, ivars via GOT):
    //     if reversed {                                                              // 0x1ce1bc41c tbz w0
    //         if let d = view.<weak slot [0x1e790e788]> (swift_unknownObjectWeakLoadStrong) {      // 0x1ce1bc42c..0x1ce1bc438
    //             d.<protocol witness at witnessTable+8>(Bool(true) /*[sp+0x10]=1*/, Bool(false) /*[sp+8]=0*/, 1 /*w2*/, Self: getObjectType(d))   // 0x1ce1bc44c..0x1ce1bc478, PAC disc 0x1827 (method identity UNRESOLVED)
    //         }
    //         let vm = view.nowPlayingController /*[0x1e790e a90] ivar*/ .<witness +0x28 of (x50,x58)>   // 0x1ce1bc48c..0x1ce1bc4a4
    //         let presentation = vm.presentation (+0x28 of the result)                                 // 0x1ce1bc4ac
    //         if presentation.<byte +0x10> == 4 { <0x1ce18f6c8>(4) on it; fall to 0x1ce1bc594 }       // 0x1ce1bc4b8..0x1ce1bc4cc (UNREAD callee)
    //         else {                                                                                    // 0x1ce1bc4f4
    //             // Observation registrar withMutation(of: presentation, keyPath: <keypath 0x1ce217c80>) { <closure 0x1ce1c2734> }  // 0x1ce1bc4fc..0x1ce1bc588
    //             // sets presentation.<byte +0x10 .. (value 4 from [sp+0x28]=4)> = 4 : a PlayerStyle-like enum case 4 (what mutation does, closure 0x1ce1c2734 UNREAD)
    //         }
    //         if isMiniPlayerInstalled(view) /*0x1ce1ba620*/ {                                          // 0x1ce1bc594..0x1ce1bc59c
    //             let p = _UIPresentationControllerDefaultVisualStyleProvider.sharedInstance().defaultSheetMetrics()
    //                         .transitionSpringParametersHighSpeed(false)                               // 0x1ce1bc5a4..0x1ce1bc5d8 (same as 0x1ce1b9f0c)
    //             let a = Animation.spring(response: p._response * <double @0x1ce1eb5c8> /*0.8 per earlier note*/, dampingFraction: p._dampingRatio, blendDuration: 0)   // 0x1ce1bc5f0..0x1ce1bc61c
    //             withAnimation(a) { closure 0x1ce1c2714(view) }  // via 0x1ce1b35e4, 0x1ce1bc644 (body UNREAD)
    //         }
    //     } else {                                                                   // 0x1ce1bc4dc
    //         if !ctx.isInteractive { <0x1ce1b9f0c>(view) }  // 0x1ce1bc4e0..0x1ce1bc4ec: the presentSheet-style spring animation already noted above
    //     }
    //   closure 0x1ce1c2734(presentation, byte) = 0x1ce18f984(presentation, byte): the withMutation body of the keypath-0x1ce217c80 property
    //     (the byte at presentation+0x10, the `style` compared with 4 at 0x1ce1bc4b8; so `presentation.<style at +0x10> = 4` in the else branch). Setter body UNREAD.
    //   closure 0x1ce1c2714(host) = 0x1ce1bc668(host, 0) READ: presentation = host.nowPlayingController.<witness +0x28>.presentation (+0x20);
    //     presentation.playerStyle = <byte 0>   // setter 0x1cdf35360 (same setter that 0x1ce1b9f0c calls with byte 1 = .fullScreen), 0x1ce1bc6f0..0x1ce1bc6f8
    //     => inside withAnimation(spring) the sheet animation sets playerStyle back to 0 (non-fullScreen).
    //   So the visible motion of NP open/close is NOT direct view property sets here: it is SwiftUI state (presentation.playerStyle / style) driven by withAnimation(spring(0.8*response, damping)).
    // helper 0x1ce1ba13c(show: Bool) on host (self = x20 = host) READ up to 0x1ce1ba2d0, tails UNREAD:
    //     guard let o = host.<ivar [0x1e790e8a0]> else { return }                                  // 0x1ce1ba160
    //     if isMiniPlayerInstalled(host) /*0x1ce1ba620*/ {                                         // 0x1ce1ba174
    //         <0x1cdee76c8>(show)                                                                  // 0x1ce1ba180 UNREAD
    //         if show { <0x1ce18b308>(o) } else { UNREAD 0x1ce1ba2d4 }                           // 0x1ce1ba184..0x1ce1ba18c
    //     } else if show {                                                                         // 0x1ce1ba198 (else branch 0x1ce1ba2e0 UNREAD)
    //         UIView.performWithoutAnimation { closure 0x1ce1c275c(o) }                            // 0x1ce1ba1a4..0x1ce1ba27c, file line 0x30a col 0x34, body UNREAD
    //     }
    //   tails READ: `show == false` in the installed case -> <0x1ce18b42c>(o) (0x1ce1ba2d8); not-installed && !show -> nothing; closure 0x1ce1c275c(o) = <0x1ce18b308>(o) (same fn as the installed&&show branch).
    //   So: show ? 0x1ce18b308(o) : 0x1ce18b42c(o) (installed); o = host.<ivar 0x1e790e8a0> (likely the miniPlayer/backdrop-like view; callee bodies UNREAD).
    // UNREAD 0x1ce1c2658 (superseded above), 0x1cdee76c8, 0x1ce18b308, 0x1ce18b42c, 0x1ce1baa98, 0x1ce18f984, 0x1ce1ba75c, 0x1ce18f6c8, 0x1ce1c26a0, 0x1ce1ba13c, global key @0x1e0160a20, completion blocks, remaining methods.
}

extension MCUI {
    // MARK: - NowPlayingViewController 0x1ce24c254 : UIViewController (GENERIC over the controller type `x`; witness table at metadata +0x58)
    // NOT declared as Swift (needs NowPlayingController protocol + NowPlayingViewModel from other files).
    // Stored properties in order (field descriptor 0x1ce24c254):
    //   nowPlayingController: x; uiHostingController: UIViewController?; collapsedVC: CollapsedTabAccessoryViewController?;
    //   expandedVC: ExpandedViewController?; subscriptions: Set<AnyCancellable>; routeObserver: ?; lazy videoPlayerDelegate: ?;
    //   weak delegate: (any NowPlayingViewControllerDelegate)?; contextMenuInteraction: UIContextMenuInteraction?;
    //   weak hostingViewController: UIViewController?; lazy geometryTrackingView: GeometryTrackingView?;
    //   deferredMiniPlayerChange: DeferredMiniPlayerChange<x>?; dismissalCancellationAnimator: UIViewPropertyAnimator?;
    //   videoFullscreenObserver: ?; backdropView: ?<x>?; tabBarSnapshot: UIView?; miniPlayerSnapshotView: UIView?;
    //   lazy tabBarBackground: UIVisualEffectView?; miniPlayerAccessoryControlsGeometry: (any ?)?
    // init(coder:) 0x1ce1c1b78: stores zero/nil to every slot after nowPlayingController, strh #2 at slot +0xb98 (a 2-byte
    //   value, = DeferredMiniPlayerChange? or enum default), then assertionFailure("init(coder:) has not been implemented"), line 0xfa.
    // init(nibName:bundle:) 0x1ce1c2500 -> reportUnimplementedInitializer("MediaCoreUI.NowPlayingViewController", "init(nibName:bundle:)")
    //
    // READ but not expressible without other files:
    // - isMiniPlayerInstalled helper 0x1ce1ba620 (called as `<bool>`): vm = nowPlayingController.<witness +0x28>; style = 0x1ce1ba3cc;
    //     if style == 4 -> 0x1ce1ba75c (UNREAD); if style <= 1 { return vm.presentation.isMiniPlayerInstalled /* +0x11, keypath 0x1ce217cb0 */ } else false.
    // - presentSheet-style animation 0x1ce1b9f0c:
    //     presentation = nowPlayingController.<witness +0x28>.presentation (+0x20), observed via keypath 0x1ce217cd8
    //     if presentation.playerStyle (+0x12) == 1 (.fullScreen) { return }                      // 0x1ce1ba014..0x1ce1ba020
    //     if <0x1ce1ba620> {                                                                      // 0x1ce1ba028
    //         let p = _UIPresentationControllerDefaultVisualStyleProvider.sharedInstance().defaultSheetMetrics()
    //                     .transitionSpringParametersHighSpeed(false)                              // 0x1ce1ba03c..0x1ce1ba068
    //         let a = Animation.spring(response: p._response * 0.8 /* d @0x1ce1eb5c8 */, dampingFraction: p._dampingRatio, blendDuration: 0)  // 0x1ce1ba09c..0x1ce1ba0ac
    //         withTransaction/withAnimation(a) { closure 0x1ce1c2780 (UNREAD) }                    // 0x1ce1ba0d8 -> 0x1ce1b35e4
    //     } else { presentation.playerStyle = .fullScreen /* setter 0x1cdf35360, byte 1 */ }        // 0x1ce1ba0e0..0x1ce1ba110
    // - viewControllerForKey(.to).cast(NowPlayingViewController); if animated==false -> presentation.playerStyle = .fullScreen
    //     (completion closure 0x1ce1c1d00, called from 0x1ce1ba8b0)
    // - layout closure 0x1ce1c1e00 (called 0x1ce1ba930): if backdrop/helper 0x1ce1bac2c ... else backdropView.frame = view.bounds
    // - AnimationController block-invoke body 0x1ce1bbe84 (via 0x1ce1c264c): loads weak nowPlayingVC (slot +0x10, swift_beginAccess),
    //     nowPlayingVC.<slot +0xcc8> (a UIView?), vc.isReversed, ctx.viewControllerForKey(.from?) cast NowPlayingViewController,
    //     UIView.performWithoutAnimation { closure 0x1ce1c36ec / 0x1ce1c310 } (isEscapingClosureAtFileLocation line 0x414 col 0x38);
    //     rest (0x1ce1bc0b0..0x1ce1bc308) UNREAD.
    // - Sheet spring response 0.3441442326 / damping 1.0: constant site NOT located in this pass.
    // UNREAD: viewDidLoad (ExpandedVC 0x1ce1bf194), NowPlayingViewController lifecycle methods 0x1ce1b4094 (os_log + window), 0x1ce1b5aa0,
    //   0x1ce1b61e8, 0x1ce1b6a6c (_Glass / sheetPresentationController adaptive style), 0x1ce1b6ea8, 0x1ce1b74d0 (transitionCoordinator
    //   notifyWhenInteractionChanges), 0x1ce1b782c, 0x1ce1b7cf4, 0x1ce1b8270, 0x1ce1b8c38 / 0x1ce1b8fc4 / 0x1ce1b93e0 (collapse logging),
    //   0x1ce1b9b08 (trait overrides), 0x1ce1bb528..0x1ce1bb918 (UIContextMenuInteractionDelegate forwarding), 0x1ce1bb020,
    //   Proxy 0x1ce24c67c (viewController weak slot; objectWillChangePublisher getter 0x1ce1bdc4c), ArtworkMetadataView, SheetUIStyle
    //   (fields _isHighContrast,_isDarkMode,_isShowingVideo: Bool + registrar, @Observable), DeferredMiniPlayerChange{kind: Kind<x>, animated: Bool}
    //   with Kind{installation(...), uninstallation(...)} (payload types unresolved).
}

@_silgen_name("_UIViewIgnoresTouchEvents")
fileprivate func mcuiViewIgnoresTouchEvents(_ view: UIView) -> Bool   // 0x1d0154b30 (UIKitCore C function, called at 0x1ce1bd738)
