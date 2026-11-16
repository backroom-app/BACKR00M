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
#if MCUI_NEEDS_NPVM
        // needs WindowProperties (0x1ce23e0cc, @Observable class of another file; fields _isViewTransitioning, _isInteractivelyResizing,
        //   _grabberTopPadding, _safeAreaInsets, _displayScale, _miniPlayerPosition, _miniPlayerContainerSize, _miniPlayerHorizontalSizeClass, _isFullscreen,
        //   _toolbarHeight, _deviceMetrics, deviceMetricsPublisher, registrar)
        var windowProperties: WindowProperties                      // field 0, cell 0x1e6368e20
        var isActive: Bool                                          // field 1; Swift init + initial values UNREAD

        // viewWillTransitionToSize:withTransitionCoordinator: thunk 0x1ce1bfe4c -> body 0x1ce1bfb68
        override func viewWillTransition(to size: CGSize, with coordinator: UIViewControllerTransitionCoordinator) {
            super.viewWillTransition(to: size, with: coordinator)   // 0x1ce1bfbbc objc_msgSendSuper2
            if isActive {                                           // 0x1ce1bfbe8: Swift vtable slot +0x70 getter call on self (identity of that slot not proven; field 1 is the only Bool)
                windowProperties.isViewTransitioning = true         // 0x1ce1bfbf8..0x1ce1bfca4 (field 0 byte +0x10, keypath 0x1ce217b58, withMutation if it was false)
                coordinator.animate(alongsideTransition: nil) { [self] _ in   // 0x1ce1bfd40, block invoke 0x1ce1c16f0 -> 0x1ce1bfd68
                    windowProperties.isViewTransitioning = false    // 0x1ce1bfd8c..0x1ce1bfe34 (cmp byte == 1 -> withMutation keypath 0x1ce217b58 else plain strb 0)
                }
            }
        }
#endif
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
        // Sizing: all three ObjC size methods are the same clamp of the incoming size (no view state is read):
        //   systemLayoutSizeFittingSize:withHorizontalFittingPriority:verticalFittingPriority: 0x1ce1be0dc (body inline),
        //   systemLayoutSizeFittingSize: 0x1ce1c3318 and sizeThatFits: 0x1ce1c331c (both thunks -> 0x1cdf1f7f8 -> 0x1ce1be060, same body)
        private func clampedSize(_ size: CGSize) -> CGSize {        // 0x1ce1be060
            var width = size.width                                  // d0
            if width <= 374 { width += -32 }                        // 0x1ce1be06c..0x1ce1be090
            else if width <= 726 { width += -40 }                   // 0x1ce1be080..0x1ce1be098
            else { width += -68 }                                   // 0x1ce1be088
            if width > 690 { width = 690 }                          // fcsel gt, 0x1ce1be0b0
            if width <= 400 { width = 400 }                         // fcsel ls, 0x1ce1be0c0
            let height = size.height > 64 ? 64 : size.height        // 0x1ce1be0d0
            return CGSize(width: width, height: height)
        }
        override func systemLayoutSizeFitting(_ targetSize: CGSize, withHorizontalFittingPriority horizontalFittingPriority: UILayoutPriority, verticalFittingPriority: UILayoutPriority) -> CGSize {
            clampedSize(targetSize)                                 // 0x1ce1be0dc
        }
        override func systemLayoutSizeFitting(_ targetSize: CGSize) -> CGSize {
            clampedSize(targetSize)                                 // 0x1ce1c3318
        }
        override func sizeThatFits(_ size: CGSize) -> CGSize {
            clampedSize(size)                                       // 0x1ce1c331c
        }
        // initWithFrame: 0x1ce1be570 -> reportUnimplementedInitializer("MediaCoreUI.MiniPlayerContainer", "init(frame:)")
        // initWithCoder: 0x1ce1be02c UNREAD (calls 0x1ce1c2560 field initializer)
        // UNREAD 0x1cdeb1434 layoutSubviews (calls shared 0x1cdeb2950), UNREAD 0x1cdeb174c didMoveToWindow (both shared with another file's view class)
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
        // subscriptions, sheetGlass, companionGlassView: initial values / users UNREAD (viewDidLoad 0x1ce1bf194)
        var onCollapseBegan: ((Bool) -> Void)?                      // field 2 (slot +0xdf8)
        var onCollapseEnded: ((Bool) -> Void)?                      // field 3 (slot +0xe00)

        // viewDidLoad 0x1ce1bf194 (thunk) -> Swift body 0x1ce1be690. READ up to 0x1ce1be834 as code; the rest is UNREAD.
        override func viewDidLoad() {
            super.viewDidLoad()                                     // 0x1ce1be7c8 objc_msgSendSuper2("viewDidLoad")
            registerForTraitChanges([UITraitAccessibilityContrast.self]) { (viewController: Self, _: UITraitCollection) in   // 0x1ce1be800..0x1ce1be834, handler 0x1ce1c16ec
                viewController.setNeedsStatusBarAppearanceUpdate()  // 0x1ce1c16ec (tail msgSend)
            }
            // UNREAD 0x1ce1be84c..0x1ce1bebd0: `Observations { ... }` (Observation.Observations.init, metadata cell 0x560) over self.windowProperties (cell 0xe20),
            //   run in a Task on MainActor (swift_task_create 0x1ce1beb3c, closure 0x1ce1c06.. UNREAD), wrapped in AnyCancellable {...}
            //   and stored into `subscriptions` (cell 0x1e6368df0, AnyCancellable.store(in:) 0x1ce1beba4 region). Glass views (sheetGlass/companionGlassView) are not touched here.
        }

        // viewDidLayoutSubviews 0x1ce1bf650 (thunk) -> body 0x1ce1bf1dc. READ in full.
        var lastSeenBounds: CGRect = .zero                          // field 0, cell 0x1e6368de8. .zero is NOT read (agent placeholder): UNREAD Swift init, read before use
#if MCUI_NEEDS_NPVM
        override func viewDidLayoutSubviews() {
            super.viewDidLayoutSubviews()                           // 0x1ce1bf224 objc_msgSendSuper2
            // helper 0x1ce1bf4b8 (0x1ce1bf228):
            if let window = view.window, let contentView {          // 0x1ce1bf4e4..0x1ce1bf520 (contentView = cell 0x1e6368e30)
                let x = (window.frame.width - view.bounds.width) * -0.5    // CGRectGetWidth(window.frame), CGRectGetWidth(view.bounds), fmul by -0.5 (0x1ce1bf58c)
                contentView.frame = CGRect(x: x, y: 0, width: window.frame.width, height: window.frame.height)   // 0x1ce1bf5d8..0x1ce1bf5e8 setFrame:
            }
            if !CGRectEqualToRect(lastSeenBounds, view.bounds) {    // 0x1ce1bf290 (view nil -> trap 0x1ce1bf4a4)
                if let backdropView {                               // cell 0x1e6368e38
                    backdropView.frame = view.bounds                // 0x1ce1bf2c8..0x1ce1bf2f4
                }
            }
            lastSeenBounds = view.bounds                            // 0x1ce1bf300..0x1ce1bf32c (stp d8..d11 to lastSeenBounds)
            let top = view.safeAreaInsets.top                       // 0x1ce1bf3b8..0x1ce1bf3d4
            if windowProperties.grabberTopPadding != top {          // 0x1ce1bf3dc fcmp; cell 0x1e6362258 = field 2 double (the only plain Double field of WindowProperties), keypath 0x1ce217b80
                windowProperties.grabberTopPadding = top            // 0x1ce1bf3e4..0x1ce1bf474 (withMutation keypath 0x1ce217b80)
            }
        }
#endif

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

// MARK: - NowPlayingViewController.AnimationController 0x1ce24c570 : _UISheetAnimationController  (nested in NowPlayingViewController<Controller>)
// The code is in the `#if MCUI_NEEDS_NPVM` class below (it needs the generic NowPlayingViewController, whose generic requirement is the
// NowPlayingController protocol of another file). ObjC method list 0x1ce1e6bc8: init 0x1ce1bc9c8, interruptibleAnimatorForTransition: 0x1ce1bbe1c,
// animationEnded: 0x1ce1bc974, .cxx_destruct 0x1ce1bca08. ObjC ivar cells: nowPlayingVC 0x1e6368cc8, completionBlocks 0x1e6368cd0, isPrepared 0x1e6368cd8.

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
    // ===== FRAME (step 1) =====================================================================================================
    // Class descriptor 0x1ce24c254, flags 0x800000d0 (generic, class, HasVTable). Superclass UIViewController (ObjC, so overrides of
    // UIKit methods are NOT in the Swift vtable; they are the ObjC method list 0x1ce1e62b8 of the pattern).
    // ObjC method list (selector -> imp; thunks go to the Swift bodies listed in the vtable below):
    //   initWithCoder: 0x1ce1b57b0 | initWithNibName:bundle: 0x1ce1bb9bc | loadView 0x1cdeec3b8 | viewDidLoad 0x1cdeed1f4 | viewDidLayoutSubviews 0x1cdec7368
    //   animationControllerForPresentedController:presentingController:sourceController: 0x1ce1ba8e8 | animationControllerForDismissedController: 0x1ce1babd0
    //   presentationController:willPresentWithAdaptiveStyle:transitionCoordinator: 0x1ce1ba86c | presentationControllerWillDismiss: 0x1ce1b81f4
    //   UIContextMenuInteractionDelegate: contextMenuInteraction:configurationForMenuAtLocation: 0x1ce1bb528,
    //     contextMenuInteraction:configuration:highlightPreviewForItemWithIdentifier: 0x1ce1baf98,
    //     contextMenuInteraction:willDisplayMenuForConfiguration:animator: 0x1ce1bb804,
    //     contextMenuInteraction:willEndForConfiguration:animator: 0x1ce1bb900,
    //     contextMenuInteraction:willPerformPreviewActionForMenuWithConfiguration:animator: 0x1ce1bb684
    //   .cxx_destruct 0x1ce1bba9c
    // Swift vtable (descriptor words from +0x54, pairs flags/impl, only entries with an impl; the rest are stored-property
    //   accessors without static impl). kind: 10 method, 12 getter, 13 setter, 1 init. j = vtable index:
    //   j1 setter 0x1ce1b3fb8 | j4 setter 0x1ce1b3fcc | j7 setter 0x1ce1b3fe0 | j16 getter 0x1cdee4964 | j19 getter 0x1ce1b4ec8 | j22 getter 0x1ce1b4efc
    //   j23 init 0x1ce1b3d68 | j25 setter 0x1ce1b57d8 | j27 method 0x1ce1b5d44 | j28 getter 0x1ce1b5de8 | j31 getter 0x1ce1b5df8
    //   j34 method 0x1ce1b6060 | j35 getter 0x1ce1b611c | j36 setter 0x1ce1b612c | j38 method 0x1cdee1050 | j39 method 0x1cdee0d48
    //   j40 method 0x1ce1b61b0 | j41 method 0x1ce1b61e8 | j43 setter 0x1ce1b74bc | j45 method 0x1ce1b74d0 | j47 setter 0x1ce1b825c
    //   j49 method 0x1ce1b8270 | j50 method 0x1ce1b8e0c | j51 method 0x1ce1b9694 | j53 method 0x1ce1b9b08 | j54 method 0x1ce1b9f0c
    //   j55 method 0x1ce1ba13c | j56 method 0x1cdee76c8 | j59 setter 0x1ce1ba3b8 | j61 getter 0x1ce1ba3cc | j62 method 0x1cdeec340
    //   j63 getter 0x1cdeeddac | j64 getter 0x1ce1ba620 (= isMiniPlayerInstalled below) | j66 setter 0x1ce1ba760 | j69 setter 0x1ce1ba774
    //   j71 method 0x1ce1ba788 | j76 method 0x1ce1bac2c | j80 method 0x1ce1bad04 | j81 getter 0x1ce1baeb8 | j82 setter 0x1ce1baf24
    //   j85 method 0x1ce1bb020 | j86 method 0x1ce1bb5a0 | j87 method 0x1ce1bb720 | j88 method 0x1ce1bb81c
    // Other nested/helper Swift code in this file's run (non-vtable): closures/helpers 0x1ce1b35e4.. (withAnimation helper 0x1ce1b35e4,
    //   performWithoutAnimation thunk 0x1ce1b3b44), lifecycle 0x1ce1b4094, DelegateAdapter (see below), Proxy 0x1ce24c67c.
    //   Method NAMES for the vtable entries are resolved while reading each body (see the per-method comments below).
    // =======================================================================================================================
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
    // UNREAD 0x1ce1b4094 NowPlayingViewController lifecycle method (~900 instr; partial look: Logger (os), weak delegate load, view.window,
    //   Observations{} Tasks, registerForTraitChanges [UITraitUserInterfaceStyle, UITraitAccessibilityContrast], Publisher.sink -> AnyCancellable.store(in: &subscriptions);
    //   os_log error "Unable set up AX invert colors suppression because no window was found."). Next unread, in order:
    //   0x1ce1b5aa0, 0x1ce1b61e8, 0x1ce1b6a6c (_Glass / sheetPresentationController adaptive style), 0x1ce1b6ea8, 0x1ce1b74d0 (transitionCoordinator
    //   notifyWhenInteractionChanges), 0x1ce1b782c, 0x1ce1b7cf4, 0x1ce1b8270, 0x1ce1b8c38 / 0x1ce1b8fc4 / 0x1ce1b93e0 (collapse logging),
    //   0x1ce1b9694 (285 instr), 0x1ce1b9b08 (trait overrides), 0x1ce1ba86c / 0x1ce1ba8e8 / 0x1ce1babd0 (presentation/animation controller delegate; allocates AnimationController),
    //   0x1ce1bb528..0x1ce1bb918 (UIContextMenuInteractionDelegate forwarding), 0x1ce1bb020, 0x1cded4854 (designated init),
    //   Proxy 0x1ce24c67c (viewController weak slot; objectWillChangePublisher getter 0x1ce1bdc4c), SheetUIStyle 0x1ce24c8ec
    //   (fields _isHighContrast,_isDarkMode,_isShowingVideo: Bool + registrar, @Observable), DeferredMiniPlayerChange{kind: Kind<x>, animated: Bool}
    //   with Kind{installation(...), uninstallation(...)} (payload types unresolved), MiniPlayerContainer layoutSubviews/didMoveToWindow (0x1cdeb1434/0x1cdeb174c),
    //   ExpandedViewController viewDidLoad Observations task (0x1ce1be84c..), ContentViewController/ExpandedViewController/MiniPlayerContainer Swift inits.
}

// ===== NowPlayingViewController (generic) AS CODE ===========================================================================
// Inside #if MCUI_NEEDS_NPVM because it needs, from other files:
//   - MCUI.NowPlayingController (protocol, the generic requirement; witness +0x28 = the NowPlayingViewModel getter, named `viewModel` here)
//   - MCUI.NPVM.NowPlayingViewModel (class; fields +0x20 presentation: Presentation, +0x28 lifecycle: Lifecycle -- both exist in MCUINowPlayingViewModel.swift)
//   - NowPlayingViewControllerDelegate, UIWindowSceneProviding, VideoPlayerDelegate, DeferredMiniPlayerChange, routeObserver / videoFullscreenObserver types
//   - private UIKit: _UISheetAnimationController (addNoninteractiveAnimations:, isReversed), UIView._setViewDelegateContentOverlayInsetsAreClean:,
//     _UIPresentationControllerDefaultVisualStyleProvider (sharedInstance, defaultSheetMetrics, transitionSpringParametersHighSpeed:, _response, _dampingRatio)
// Methods whose body is not read yet are CALLED here under the name `unread_<addr>`; their declaration is a TODO of the next pass.
#if MCUI_NEEDS_NPVM
extension MCUI {
    // 0x1ce24c254; field descriptor order (see FRAME above)
    class NowPlayingViewController<Controller: NowPlayingController>: UIViewController {
        var nowPlayingController: Controller                                     // field 0
        var uiHostingController: UIViewController?                              // 1
        fileprivate var collapsedVC: CollapsedTabAccessoryViewController?       // 2
        fileprivate var expandedVC: ExpandedViewController?                     // 3
        var subscriptions: Set<AnyCancellable>                                  // 4
        // routeObserver (5), lazy videoPlayerDelegate (6) : type names unresolved in the field descriptor ("<?>") UNREAD
        weak var delegate: (any NowPlayingViewControllerDelegate)?              // 7
        var contextMenuInteraction: UIContextMenuInteraction?                   // 8
        weak var hostingViewController: UIViewController?                       // 9
        fileprivate lazy var geometryTrackingView: GeometryTrackingView? = nil  // 10 (initializer UNREAD)
        var deferredMiniPlayerChange: DeferredMiniPlayerChange<Controller>?     // 11 (type UNREAD, see below)
        var dismissalCancellationAnimator: UIViewPropertyAnimator?              // 12
        // videoFullscreenObserver (13): type UNREAD
        // backdropView: NowPlayingViewController<Controller>.BackdropView? (14) (BackdropView class 0x1ce24b0b4 is in another file)
        var tabBarSnapshot: UIView?                                             // 15
        var miniPlayerSnapshotView: UIView?                                     // 16
        lazy var tabBarBackground: UIVisualEffectView? = nil                    // 17 (initializer UNREAD)
        // miniPlayerAccessoryControlsGeometry: (any <protocol UNREAD>)?       // 18

        // init(coder:) 0x1ce1b57b0 (ObjC) -> Swift 0x1ce1c1b78: assertionFailure("init(coder:) has not been implemented"), line 0xfa
        // init(nibName:bundle:) 0x1ce1bb9bc -> 0x1ce1c2500: reportUnimplementedInitializer("MediaCoreUI.NowPlayingViewController", "init(nibName:bundle:)")
        // designated Swift init (vtable j23, allocating 0x1ce1b3d68 = allocWithZone + call 0x1cded4854): UNREAD 0x1cded4854

        // MARK: j64 getter 0x1ce1ba620  isMiniPlayerInstalled (used by every caller below)
        var isMiniPlayerInstalled: Bool {
            let vm = nowPlayingController.viewModel                          // witness +0x28 (0x1ce1ba690)
            let presentation = vm.presentation                               // +0x20 (0x1ce1ba698)
            let style = unread_1ce1ba3cc()                                   // 0x1ce1ba6ac: getter j61, result struct, byte at +0x11 read at 0x1ce1ba6b0
            // style == 4 -> 0x1ce1ba75c (an unreachable trap word before the setter j66); style <= 1 -> read presentation.isMiniPlayerInstalled
            if style <= 1 { return presentation.isMiniPlayerInstalled }      // keypath 0x1ce217cb0, byte +0x11 (0x1ce1ba72c)
            return false                                                     // 0x1ce1ba744
        }
        // getter j61 0x1ce1ba3cc (READ half): vm = nowPlayingController.viewModel; Observation access keypath 0x1ce217c20 on vm.<+0xa8 object>;
        //   copies a 0x39-byte struct out of it (+0x260 cell); if its tag word (x20 & 0xff00) == 0x500 uses `self.view.window` (via 0x1ce1b5df8 getter j31
        //   and msgSend window) else copies the struct to the result; finally 0x1cdf3f7f4(window, vm.<+0xa8>) fills the result. UNREAD 0x1cdf3f7f4, 0x1ce1b5df8.

        // MARK: j54 0x1ce1b9f0c (presentSheet-style spring animation), READ in full except closure 0x1ce1c2780
        func unread_1ce1b9f0c() {
            let presentation = nowPlayingController.viewModel.presentation   // observed via keypath 0x1ce217cd8
            if presentation.playerStyle == .fullScreen { return }            // 0x1ce1ba014..0x1ce1ba020 (+0x12 == 1)
            if isMiniPlayerInstalled {                                       // 0x1ce1ba028
                let p = _UIPresentationControllerDefaultVisualStyleProvider.sharedInstance().defaultSheetMetrics()
                    .transitionSpringParametersHighSpeed(false)              // 0x1ce1ba03c..0x1ce1ba068
                let a = Animation.spring(response: p._response * 0.8 /* d @0x1ce1eb5c8 */, dampingFraction: p._dampingRatio, blendDuration: 0)  // 0x1ce1ba09c..0x1ce1ba0ac
                withAnimation(a) {                                           // 0x1ce1ba0d8 -> 0x1ce1b35e4, closure 0x1ce1c2780 -> 0x1ce1bc668(self, 1)
                    nowPlayingController.viewModel.presentation.playerStyle = .fullScreen   // 0x1ce1bc668 with flag 1 (flag 0 = .mini)
                }
            } else {
                presentation.playerStyle = .fullScreen                       // 0x1ce1ba0e0..0x1ce1ba110 (setter 0x1cdf35360, byte 1)
            }
        }

        // MARK: j55 0x1ce1ba13c  show(_ show: Bool) -- READ, callees 0x1cdee76c8 / 0x1ce18b308 / 0x1ce18b42c UNREAD
        // func unread_1ce1ba13c(_ show: Bool) {  (body only partly resolved: the ivar cell 0x1e790e8a0 is not mapped to a field name)
        //     guard let o = <cell 0x1e790e8a0> else { return }                // 0x1ce1ba160
        //     if isMiniPlayerInstalled {                                      // 0x1ce1ba174
        //         unread_1cdee76c8(show)                                      // 0x1ce1ba180
        //         if show { unread_1ce18b308(o) } else { unread_1ce18b42c(o) }   // 0x1ce1ba184..0x1ce1ba18c, 0x1ce1ba2d8
        //     } else if show {                                                // 0x1ce1ba198
        //         UIView.performWithoutAnimation { unread_1ce18b308(o) }      // 0x1ce1ba1a4..0x1ce1ba27c (closure 0x1ce1c275c), file line 0x30a col 0x34
        //     }
        // }

        // MARK: j51 0x1ce1b9694 (called with `true` from animationEnded when phase == .collapsing): body 285 instructions, READ only partly:
        //   reads two ivar cells (0x1e790e8.. objects, retained), weak delegate (swift_unknownObjectWeakLoadStrong 0x1ce1b97f8),
        //   vm lifecycle (+0x28) keypath 0x1ce217c80 withMutation, then creates a MainActor Task (swift_task_create 0x1ce1b9abc). UNREAD.

        // ===== AnimationController 0x1ce24c570 =====================================================================
        final class AnimationController: _UISheetAnimationController {
            var nowPlayingVC: NowPlayingViewController<Controller>               // field 0, cell 0x1e6368cc8 (strong: released by .cxx_destruct 0x1ce1bca08)
            var completionBlocks: [(Bool) -> Void] = []                          // field 1, cell 0x1e6368cd0 (bridgeObjectRelease in .cxx_destruct)
            var isPrepared: Bool = false                                         // field 2, cell 0x1e6368cd8
            // init() 0x1ce1bc9c8 -> reportUnimplementedInitializer("MediaCoreUI.AnimationController", "init()") (0x1ce1c2530)
            // designated Swift init (stores nowPlayingVC): UNREAD (not in the ObjC list)

            // interruptibleAnimatorForTransition: thunk 0x1ce1bbe1c -> Swift 0x1ce1bbc4c
            override func interruptibleAnimator(using transitionContext: UIViewControllerContextTransitioning) -> UIViewImplicitlyAnimating {
                prepare(using: transitionContext)                                // 0x1ce1bbc78 -> 0x1ce1bbcbc
                return super.interruptibleAnimator(using: transitionContext)     // 0x1ce1bbc90 objc_msgSendSuper2
            }

            // 0x1ce1bbcbc
            private func prepare(using transitionContext: UIViewControllerContextTransitioning) {
                guard !isPrepared else { return }                                // 0x1ce1bbd14
                // weak box of self (0x1ce1bbd38), generic payload box (0x1ce1bbd5c); block invoke 0x1ce1c264c -> body 0x1ce1bbe84
                addNoninteractiveAnimations { [weak self] ctx in                 // 0x1ce1bbdf0
                    guard let self else { return }                               // weak slot +0x10 of the box, 0x1ce1bbec4..0x1ce1bbed4
                    let host = self.nowPlayingVC                                 // 0x1ce1bbed8..0x1ce1bbee4 (cell 0x1e6368cc8)
                    let reversed = self.isReversed                               // 0x1ce1bbef0
                    if !reversed {                                               // 0x1ce1bbefc
                        // key = *_UITransitionContextToViewControllerKey (GOT 0x1e0160a20 -> UIKitCore 0x1e05ecd58), 0x1ce1bbf00..0x1ce1bbf10
                        if let to = ctx.viewController(forKey: .to) {
                            if let npvc = to as? NowPlayingViewController<Controller> {     // swift_dynamicCastClass 0x1ce1bbf34
                                if npvc.isMiniPlayerInstalled {                  // 0x1ce1bbf40 (0x1ce1ba620)
                                    UIView.performWithoutAnimation {             // closure 0x1ce1c26ec, file line 0x414 col 0x38
                                        host.unread_1ce1b57ec(npvc)              // 0x1ce1c26ec -> 0x1ce1b57ec(self: host, arg: npvc): child-VC swap, UNREAD as code (see notes below)
                                    }
                                } else {
                                    npvc.view?._setViewDelegateContentOverlayInsetsAreClean(false)   // 0x1ce1bc080..0x1ce1bc09c
                                }
                            }
                        }
                    }
                    if !ctx.isInteractive {                                      // 0x1ce1bc0bc
                        host.unread_1ce1ba13c(!reversed)                         // 0x1ce1bc0c4 (eor w19,#1)
                    }
                    UIView.performWithoutAnimation {                             // closure 0x1ce1c2658, file line 0x438 col 0x30
                        host.unread_1ce1bc350()                                  // 0x1ce1bc350, see below
                    }
                    UIView.performWithoutAnimation {                             // closure 0x1ce1c26a0, file line 0x43f col 0x30
                        host.unread_1ce1bc3c4(reversed: reversed, ctx: ctx)      // 0x1ce1bc3c4
                    }
                }
                isPrepared = true                                                // 0x1ce1bbdfc
            }

            // animationEnded: thunk 0x1ce1bc974 -> Swift 0x1ce1bc718
            override func animationEnded(_ transitionCompleted: Bool) {
                for block in completionBlocks { block(transitionCompleted) }     // 0x1ce1bc78c..0x1ce1bc7c4 (blraa x9, disc 0xd983)
                completionBlocks = []                                            // 0x1ce1bc7d4..0x1ce1bc7e4 (empty-array singleton)
                if isReversed {                                                  // 0x1ce1bc7ec
                    if transitionCompleted {                                     // 0x1ce1bc800 tbz w22,#0
                        let lifecycle = nowPlayingVC.nowPlayingController.viewModel.lifecycle   // witness +0x28, then +0x28
                        if lifecycle.transitionPhase == .collapsing {            // keypath 0x1ce217c80, byte +0x10 == 4 (0x1ce1bc8c0)
                            nowPlayingVC.unread_1ce1b9694(true)                  // 0x1ce1bc8d8
                        }
                    }
                }
            }
        }

        // closure bodies called by the animation block (host = the AnimationController's nowPlayingVC):
        // 0x1ce1bc350 (closure 0x1ce1c2658) READ: guard let x = <cell 0x1e790e880> else { trap }; let m = x.<cell 0x1e6368d88>;
        //     m.<0x1ce1baa98>(isMiniPlayerInstalled)   // x is the CollapsedTabAccessoryViewController (presentationViewModel slot): helper UNREAD
        // 0x1ce1bc3c4 (closure 0x1ce1c26a0) READ (calls into UNREAD 0x1ce1b9f0c-body closure and delegate witness):
        func unread_1ce1bc3c4(reversed: Bool, ctx: UIViewControllerContextTransitioning) {
            if reversed {                                                        // 0x1ce1bc41c
                // if let d = <weak cell 0x1e790e788> { d.<NowPlayingViewControllerDelegate witness +8, PAC 0x1827>(true, false, 1) }   // 0x1ce1bc42c..0x1ce1bc478 UNREAD name
                let lifecycle = nowPlayingController.viewModel.lifecycle        // 0x1ce1bc48c..0x1ce1bc4ac (+0x28)
                lifecycle.transitionPhase = .collapsing                          // 0x1ce1bc4b8..0x1ce1bc588 (4 == .collapsing; equal -> 0x1ce18f6c8(4), else withMutation keypath 0x1ce217c80)
                if isMiniPlayerInstalled {                                       // 0x1ce1bc594
                    let p = _UIPresentationControllerDefaultVisualStyleProvider.sharedInstance().defaultSheetMetrics()
                        .transitionSpringParametersHighSpeed(false)              // 0x1ce1bc5a4..0x1ce1bc5d8
                    let a = Animation.spring(response: p._response * 0.8 /* d @0x1ce1eb5c8 */, dampingFraction: p._dampingRatio, blendDuration: 0)   // 0x1ce1bc5f0..0x1ce1bc61c
                    withAnimation(a) {                                           // 0x1ce1bc644 -> closure 0x1ce1c2714 -> 0x1ce1bc668(host, 0)
                        nowPlayingController.viewModel.presentation.playerStyle = .mini   // 0x1ce1bc668: presentation (+0x20).playerStyle = byte 0 (setter 0x1cdf35360)
                    }
                }
            } else {                                                             // 0x1ce1bc4dc
                if !ctx.isInteractive { unread_1ce1b9f0c() }                     // 0x1ce1bc4e0..0x1ce1bc4ec
            }
        }
        // 0x1ce1b57ec(self: host, arg: npvc) READ (closure 0x1ce1c26ec), child-VC swap; ivar cells A=0x1e790e898 B=0x1e790e888 C=0x1e790e880 D=0x1e790e8a0
        //   unresolved to NPVC field names (cell->field mapping not proven; cell 0x1e790ea90 is field 0 nowPlayingController), so kept as notes:
        //   guard let a = A else { trap }; if a.parent != nil { a.willMove(toParent: nil); a.removeFromParent() }
        //   if let b = B { src = (npvc == <class metadata 0x1cdeee0bc(0)>) ? C : B; src.<witness +0x78>(false); swap tmp = ret.<cell 0x1e6368e30>...; call [+0xa0](tmp) }
        //   helper 0x1ce1bdf84(D) twice; old = npvc.<cell e30>; npvc.<cell e30> = a.view; call npvc.[+0xa0](old);
        //   if B === npvc { A.addChild(npvc); A.didMove(toParent: npvc) }; npvc.[+0x78](true)
    }
}
#endif

@_silgen_name("_UIViewIgnoresTouchEvents")
fileprivate func mcuiViewIgnoresTouchEvents(_ view: UIView) -> Bool   // 0x1d0154b30 (UIKitCore C function, called at 0x1ce1bd738)
