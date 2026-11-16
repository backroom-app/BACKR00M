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
