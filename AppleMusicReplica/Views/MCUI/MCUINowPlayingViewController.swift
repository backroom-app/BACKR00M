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
import Combine

extension MCUI {
    // MARK: - PassthroughView (file-private) 0x1ce24c5d4, ObjC class _TtC11MediaCoreUIP33_0349...15PassthroughView : UIView
    // ivars (ObjC order): onWindowReceived (+0xd60 slot), onWindowChanged (+0xd68 slot). Field types from the field descriptor.
    fileprivate final class PassthroughView: UIView {
        // setter 0x1ce1bd468: store new value (releasing old), then if self.window != nil call the stored closure.
        var onWindowReceived: (() -> Void)? {                       // field 0
            didSet {
                if window != nil {
                    onWindowReceived?()                              // 0x1ce1bd4e0
                    onWindowReceived = nil                           // 0x1ce1bd518
                }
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
    final class GeometryTrackingView: UIView {
        let onGeometryChanged: @MainActor (UIView) -> Void                  // 0x1ce1b5ee0

        init(onGeometryChanged: @escaping @MainActor (UIView) -> Void) {    // 0x1ce1b5e98..0x1ce1b5ee0
            self.onGeometryChanged = onGeometryChanged
            super.init(frame: .zero)                                        // 0x1ce1b5ee8..0x1ce1b5f0c
        }

        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented", file: "MediaCoreUI/NowPlayingViewController.swift", line: 1229)  // 0x1ce1bd868
        }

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

protocol NowPlayingViewControllerDelegate: AnyObject {
#if MCUI_NEEDS_NPVM
    func willTransition(from: MCUI.NPVM.PlayerStyle, to: MCUI.NPVM.PlayerStyle, animated: Bool)  // 0x1ce0b91a0
    func didTransition(from: MCUI.NPVM.PlayerStyle, to: MCUI.NPVM.PlayerStyle, animated: Bool)  // 0x1ce0b9498
#endif
}

extension MCUI {
    // MARK: - ContentViewController (file-private) 0x1ce24c838 : UIViewController
    // fields: windowProperties:<WindowProperties?>, isActive:Bool, contentView:UIView?, backdropView:UIView?
    class ContentViewController: UIViewController {
#if MCUI_NEEDS_NPVM
        // needs WindowProperties (0x1ce23e0cc, @Observable class of another file; fields _isViewTransitioning, _isInteractivelyResizing,
        //   _grabberTopPadding, _safeAreaInsets, _displayScale, _miniPlayerPosition, _miniPlayerContainerSize, _miniPlayerHorizontalSizeClass, _isFullscreen,
        //   _toolbarHeight, _deviceMetrics, deviceMetricsPublisher, registrar)
        var windowProperties: NPVM.WindowProperties                      // 0x1e6368e20
        var isActive: Bool

        // 0x1ce1bf870
        init(windowProperties: NPVM.WindowProperties) {
            // 0x1ce1bf90c
            self.windowProperties = windowProperties
            // 0x1ce1bf8e8
            self.isActive = false
            // 0x1ce1bf914
            super.init(nibName: nil, bundle: nil)
        }

        // 0x1ce1bfae8
        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }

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
    final class CollapsedTabAccessoryViewController: ContentViewController {
        // miniPlayerContainer / presentationViewModel (weak slots +0xd88/+0xd90) initial values UNREAD
        // loadView 0x1ce1bde84
        override func loadView() {
            view = PassthroughView()                                // 0x1ce1bde9c -> 0x1cdeec5fc -> class 0x1e7905838; 0x1ce1bdecc setView:
        }
#if MCUI_NEEDS_MCUI
        var miniPlayerContainer: MiniPlayerContainer                // field 0, 0x1e6368d88; UNREAD designated Swift initializer
        weak var presentationViewModel: NPVM.Presentation?          // field 1, 0x1e6368d90
#if MCUI_NEEDS_NPVM
        // 0x1cdeecbec
        init(windowProperties: NPVM.WindowProperties, tabController: UITabBarController?, presentationViewModel: NPVM.Presentation?) {
            miniPlayerContainer = MiniPlayerContainer(tabController: tabController, windowProperties: windowProperties)
            super.init(windowProperties: windowProperties)
            self.presentationViewModel = presentationViewModel
        }
        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }
#endif

        // 0x1cdebd9dc
        @available(iOS 26.0, *)
        func fn_1cdebd9dc(_ animated: Bool) {
            if presentationViewModel?.isMiniPlayerInstalled == true { // 0x1cdebdacc..0x1cdebdb58
                MCUI.nowPlayingLogger.log("Not installing mini player as it is already installed") // 0x1cdebdb5c..0x1cdebdc24
                return
            }
            let container = miniPlayerContainer                    // 0x1cdebdc28..0x1cdebdc30
            guard let tabController = container.tabController else { return } // 0x1cdebdc34..0x1cdebdc44
            container.isInstalling = true                           // 0x1cdebdc4c..0x1cdebdc58
            container.resetIsInstallingTask = Task { @MainActor [container] in // 0x1cdebdc5c..0x1cdebde28; closure 0x1ce1c3144 -> 0x1ce1be158
                try? await Task.sleep(for: .seconds(0.5), clock: .continuous) // 0x1ce1be278..0x1ce1be324 (nil tolerance); error discarded 0x1ce1be3dc
                if !Task.isCancelled { container.isInstalling = false }      // 0x1ce1be47c..0x1ce1be490 / error path 0x1ce1be51c..0x1ce1be530
            }
            let accessory = UITabAccessory(contentView: container)   // 0x1cdebde2c..0x1cdebde3c: initWithContentView:
            tabController.setBottomAccessory(accessory, animated: animated) // 0x1cdebde44..0x1cdebde50: setBottomAccessory:animated:
            presentationViewModel?.isMiniPlayerInstalled = true     // 0x1cdebde5c..0x1cdebdf34
        }
#endif
        // .cxx_destruct 0x1ce1bdf38
    }

    // MARK: - CollapsedTabAccessoryViewController.MiniPlayerContainer 0x1ce24c7b0 : UIView
    // fields: windowProperties(weak), hidesBackground:Bool, stashedBackground:(any ...)?, isActive:Bool, tabController:UITabBarController?(weak),
    //         subscriptions:Set<AnyCancellable>, isInstalling:Bool, resetIsInstallingTask:Task<Void,?>?, contentView:UIView?
    final class MiniPlayerContainer: UIView {
#if MCUI_NEEDS_MCUI
        weak var windowProperties: NPVM.WindowProperties?               // 0x1ce1c2570..0x1ce1c2580
#endif
        var hidesBackground = false                                // 0x1ce1c2584..0x1ce1c258c
#if MCUI_APPLE_INTERNAL && MCUI_UNRESOLVED_UIVIEW_MATERIAL
        var stashedBackground: (any UIView.Material)?               // 0x1ce1c2590..0x1ce1c25a4: nil; symbolic ref -> 0x18666038c
#endif
        var isActive = false                                       // 0x1ce1c25a8..0x1ce1c25b0
        weak var tabController: UITabBarController?                 // 0x1ce1c25b4..0x1ce1c25c4: nil
        var subscriptions: Set<AnyCancellable> = []                 // 0x1ce1c25c8..0x1ce1c25d8: empty set singleton
        var isInstalling = false                                   // 0x1ce1c25dc..0x1ce1c25e4
        var resetIsInstallingTask: Task<Void, Never>?               // 0x1ce1c25e8..0x1ce1c25f0: nil

        // 0x1ce1bdccc
        @available(iOS 26.0, *)
        func fn_1ce1bdccc(_ animated: Bool) {
            resetIsInstallingTask?.cancel()                        // 0x1ce1bdcec..0x1ce1bdd1c
            isInstalling = false                                   // 0x1ce1bdd24..0x1ce1bdd2c
            tabController?.setBottomAccessory(nil, animated: animated) // 0x1ce1bdd30..0x1ce1bdd50
        }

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
#if MCUI_NEEDS_MCUI
        // 0x1cdee98f4
        init(tabController: UITabBarController?, windowProperties: NPVM.WindowProperties?) {
            self.tabController = tabController
            self.windowProperties = windowProperties
            super.init(frame: .zero)
        }
#endif
        // initWithFrame: 0x1ce1be570 -> reportUnimplementedInitializer("MediaCoreUI.MiniPlayerContainer", "init(frame:)")
        // 0x1ce1be02c -> 0x1ce1c2560: initializes fields, then traps; this is not a usable container initializer.
        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented") // 0x1ce1c2600..0x1ce1c2644, source line 0x596
        }
#if MCUI_NEEDS_MCUI
        override func layoutSubviews() {
            super.layoutSubviews()                                  // 0x1cdeb2a00..0x1cdeb2a10
            guard let window, let windowProperties else { return }   // 0x1cdeb2a14..0x1cdeb2a3c
            if let contentView {                                    // 0x1cdeb2a44..0x1cdeb2a50
                let x = (window.bounds.width - bounds.width) * -0.5   // 0x1cdeb2a5c..0x1cdeb2a84
                contentView.frame = CGRect(x: x, y: 0, width: window.bounds.width, height: window.bounds.height) // 0x1cdeb2a88..0x1cdeb2adc
            }
            let containerWidth = bounds.width                       // 0x1cdeb2b54
            let containerHeight = bounds.height                     // 0x1cdeb2b58
            let environment = traitCollection.tabAccessoryEnvironment.rawValue // 0x1cdeb2b78
            let position: NPVM.NowPlayingMiniPlayerPosition? = environment == 2 ? .regular : (environment == 3 ? .inline : nil) // 0x1cdeb2b94
            windowProperties.miniPlayerHorizontalSizeClass = UserInterfaceSizeClass(traitCollection.horizontalSizeClass) // 0x1cdeb2bc0
            if traitCollection.horizontalSizeClass == .compact {    // 0x1cdeb2be8
                if isInstalling { windowProperties.fn_1cdff1384(animated: false, size: CGSize(width: containerWidth, height: containerHeight), position: position); return } // 0x1cdeb2c20
                if (windowProperties.miniPlayerContainerSize.width != 0 || windowProperties.miniPlayerContainerSize.height != 0) && (containerWidth != 0 || containerHeight != 0) && !windowProperties.isInteractivelyResizing && !windowProperties.isViewTransitioning { // 0x1cdeb2cdc
                    withAnimation(unread_1e790c390()) {             // 0x1cdeb2d2c
                        windowProperties.fn_1cdff1384(animated: true, size: CGSize(width: containerWidth, height: containerHeight), position: position) // 0x1cdff19e0
                    }
                    return
                }
            }
            windowProperties.fn_1cdff1384(animated: false, size: CGSize(width: containerWidth, height: containerHeight), position: position) // 0x1cdeb2d78
        }
#endif
        override func didMoveToWindow() {
            super.didMoveToWindow() // 0x1cdeb1784
            setNeedsLayout()         // 0x1cdeb178c
        }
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
    final class ExpandedViewController: ContentViewController {
        // subscriptions, sheetGlass, companionGlassView: initial values / users UNREAD (viewDidLoad 0x1ce1bf194)
        var subscriptions: Set<AnyCancellable> = []                 // 0x1ce1bf870
        var onCollapseBegan: ((Bool) -> Void)?                      // field 2 (slot +0xdf8)
        var onCollapseEnded: ((Bool) -> Void)?                      // field 3 (slot +0xe00)

        // viewDidLoad 0x1ce1bf194 (thunk) -> Swift body 0x1ce1be690. READ up to 0x1ce1be834 as code; the rest is UNREAD.
        override func viewDidLoad() {
            super.viewDidLoad()                                     // 0x1ce1be7c8 objc_msgSendSuper2("viewDidLoad")
            registerForTraitChanges([UITraitAccessibilityContrast.self]) { (viewController: Self, _: UITraitCollection) in   // 0x1ce1be800..0x1ce1be834, handler 0x1ce1c16ec
                viewController.setNeedsStatusBarAppearanceUpdate()  // 0x1ce1c16ec (tail msgSend)
            }
#if MCUI_NEEDS_NPVM
            let windowProperties = self.windowProperties                                    // 0x1ce1be84c
            let padding = Observations { windowProperties.grabberTopPadding }               // 0x1ce1be854
            let task = Task { @MainActor [weak self] in                                     // 0x1ce1be8c8
                for await value in padding {                                                // 0x1ce1bedf0
                    self?.unread_1ce1beea0(value)                                           // UNREAD 0x1ce1beea0
                }
            }
            AnyCancellable { task.cancel() }                                                // 0x1ce1beb5c
                .store(in: &subscriptions)                                                  // 0x1ce1be97c
#endif
        }

        // UNREAD 0x1ce1beea0
        func unread_1ce1beea0(_ value: CGFloat) {
            fatalError("UNREAD 0x1ce1beea0")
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

#if MCUI_NEEDS_MCUI
extension MCUI {
    // 0x1ce24c968 / 0x1ce24c9a4: both Kind field records have a zero relative type reference (no payload).
    struct DeferredMiniPlayerChange<Controller: NowPlayingController> {
        var kind: Kind
        var animated: Bool
        enum Kind {
            case installation
            case uninstallation
        }
    }
}
#endif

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
func port1cdf3f7f4(selfView: UIView, windowProperties: MCUI.NPVM.WindowProperties) -> MCUI.NPVM.DeviceMetrics {
    let bounds = selfView.bounds
    let width = bounds.size.width
    let height = bounds.size.height

    var nativeScale: CGFloat = 1
    var scale: CGFloat = 1
    if let window = selfView.window { nativeScale = window.screen.nativeScale }
    if let window = selfView.window { scale = window.screen.scale }
    let ratio = nativeScale / scale
    let sizeClass = fn_1cdf40404((width * ratio).rounded(), (height * ratio).rounded())

    let horizontalSizeClass = UITraitCollection.current.horizontalSizeClass
    let idiom = UIDevice.current.userInterfaceIdiom

    var mode: UInt8 = 0
    if uiEnhancedLandscapeEnabled() {
        if fn_1cdeacd2c(CGSize(width: width, height: height)) >= 1.25 {
            mode = height >= 669 ? 3 : 1
        } else {
            mode = (width > 600 && width < height && height >= 1000) ? 2 : 0
        }
    } else {
        mode = 0
        if idiom == .pad && horizontalSizeClass == .regular {
            mode = 2 + (width >= 1024 && height < width ? 1 : 0)
        }
    }

    let insets = selfView.safeAreaInsets
    let top = insets.top
    let left = insets.left
    let bottom = insets.bottom
    let right = insets.right
    let layoutIsLeftToRight = selfView.effectiveUserInterfaceLayoutDirection == .leftToRight

    let (rectA, rectB, rectC) = fn_1cdfda3dc(selfView, 48)
    let grabber = windowProperties.grabberTopPadding

    let d14: CGFloat
    let d13: CGFloat
    let d15: CGFloat
    switch mode {
    case 0:
        d14 = 23
        d13 = 32
        d15 = d13
    case 1:
        d14 = 24
        d13 = max(24 - (layoutIsLeftToRight ? right : left), 8)
        d15 = 24
    case 2:
        d14 = 23
        d13 = 78
        d15 = d13
    default:
        d14 = 16
        d13 = 52
        d15 = d13
    }

    let topBase = (grabber + 4) + 13
    let topCandidate = max(rectA.minY, rectB.minY) - top
    let topMargin = max(topCandidate, topBase)

    let bottomCandidate = max(height - rectC.maxY, 8) - bottom
    let bottomMargin = d14 + bottomCandidate

    let layouts: [MCUI.DeviceMetricsLayout] = [.compact, .compactLandscape, .regular, .regularExtended]
    return MCUI.NPVM.DeviceMetrics(
        size: CGSize(width: width, height: height),
        layout: layouts[Int(mode)],
        layoutMargins: EdgeInsets(top: topMargin, leading: d15, bottom: bottomMargin, trailing: d13),
        sizeClass: sizeClass
    )
}

// 0x1cdf40404
func fn_1cdf40404(_ width: CGFloat, _ height: CGFloat) -> MCUI.NPVM.DeviceMetricsSizeClass {
    let minSide = min(width, height)
    let maxSide = max(width, height)
    let index: Int
    if minSide >= 744 {
        if minSide <= 744 { index = 0 }
        else if minSide <= 768 { index = 1 }
        else if minSide <= 810 { index = 2 }
        else if minSide <= 820 { index = 3 }
        else if minSide <= 834 { index = maxSide <= 1112 ? 4 : 5 }
        else { index = 6 }
    } else if minSide <= 375 {
        index = maxSide > 667 ? 1 : 0
    } else if minSide <= 393 {
        index = maxSide <= 844 ? 2 : 3
    } else if minSide <= 414 {
        index = 4
    } else {
        index = minSide <= 428 ? 5 : 6
    }
    let classes: [MCUI.NPVM.DeviceMetricsSizeClass] = [.class1, .class2, .class3, .class4, .class5, .class6, .class7]
    return classes[index]
}

// 0x1cdfda3dc
func fn_1cdfda3dc(_ view: UIView, _ extent: CGFloat) -> (CGRect, CGRect, CGRect) {
    let bounds1 = view.bounds
    let region1 = UIView.LayoutRegion.barOnEdge(NSDirectionalRectEdge(rawValue: 2), extent: extent)
    let insets1 = view.edgeInsets(for: region1)
    let rectA = fn_1cdeac8ec(bounds1, insets1)

    let bounds2 = view.bounds
    let region2 = UIView.LayoutRegion.barOnEdge(NSDirectionalRectEdge(rawValue: 4), extent: extent)
    let insets2 = view.edgeInsets(for: region2)
    let rectB = fn_1cdeac8ec(bounds2, insets2)

    let bounds3 = view.bounds
    let region3 = UIView.LayoutRegion.barOnEdge(NSDirectionalRectEdge(rawValue: 8), extent: extent)
    let insets3 = view.edgeInsets(for: region3)
    let rectC = fn_1cdeac8ec(bounds3, insets3)
    return (rectA, rectB, rectC)
}

// 0x1cdeacd2c
func fn_1cdeacd2c(_ size: CGSize) -> CGFloat {
    let width = size.width
    let height = size.height
    if height == 0 { return 0 }
    let magnitude = Double(height).magnitude
    if magnitude.bitPattern > 0x7fef_ffff_ffff_ffff { return width / height }
    let minimum = max(magnitude * 0x1p-52, Double.leastNonzeroMagnitude)
    if magnitude <= minimum { return 0 }
    return width / height
}

extension UIView.LayoutRegion {
    @_silgen_name("_$sSo6UIViewC5UIKitE12LayoutRegionV9barOnEdge_6extentAESo017NSDirectionalRectG0V_12CoreGraphics7CGFloatVtFZ")
    static func barOnEdge(_ edge: NSDirectionalRectEdge, extent: CGFloat) -> UIView.LayoutRegion
}

// 0x1cdeac8ec
func fn_1cdeac8ec(_ bounds: CGRect, _ insets: UIEdgeInsets) -> CGRect {
    let horizontal = insets.left + insets.right
    let vertical = insets.top + insets.bottom
    return CGRect(
        x: bounds.origin.x + insets.left,
        y: bounds.origin.y + insets.top,
        width: bounds.size.width - horizontal,
        height: bounds.size.height - vertical
    )
}

func uiEnhancedLandscapeEnabled() -> Bool {
    mcuiUIEnhancedLandscapeEnabled!()
}


// UNREAD 0x1cded4c58
func unread_1cded4c58(_ viewModel: Any, _ owner: AnyObject) -> AnyObject {
    preconditionFailure("UNREAD 0x1cded4c58")
}

// UNREAD 0x1cdf5b094
func unread_1cdf5b094(_ backgroundArtwork: AnyObject) {
    preconditionFailure("UNREAD 0x1cdf5b094")
}

// UNREAD 0x1cded4cb8
func unread_1cded4cb8(_ viewModel: Any) -> AnyPublisher<UInt8, Never> {
    preconditionFailure("UNREAD 0x1cded4cb8")
}

// UNREAD 0x1cded4e18
func unread_1cded4e18(_ viewModel: Any) {
    preconditionFailure("UNREAD 0x1cded4e18")
}

func unread_1ce1c2b84(_ value: UInt8) {
    preconditionFailure("UNREAD 0x1ce1c2b84")
}

// UNREAD 0x1cded5668
func unread_1cded5668(_ artwork: Any) {
    preconditionFailure("UNREAD 0x1cded5668")
}

// UNREAD 0x1cded5764
func unread_1cded5764(_ artwork: Any) {
    preconditionFailure("UNREAD 0x1cded5764")
}

// UNREAD 0x1cded5820
func unread_1cded5820() {
    preconditionFailure("UNREAD 0x1cded5820")
}

// UNREAD 0x1cdee4964
func unread_1cdee4964(_ owner: AnyObject) -> AnyPublisher<UInt8, Never> {
    preconditionFailure("UNREAD 0x1cdee4964")
}

// UNREAD 0x1ce1b5aa0
func unread_1ce1b5aa0(_ value: UInt8, _ owner: AnyObject?, _ hostingController: UIViewController) {
    preconditionFailure("UNREAD 0x1ce1b5aa0")
}

// UNREAD 0x1e790c390
func unread_1e790c390() -> Animation? {
    preconditionFailure("UNREAD 0x1e790c390")
}

#if MCUI_NEEDS_NPVM
extension NPVM.WindowProperties {
    // 0x1cdff1384
    func fn_1cdff1384(animated: Bool, size: CGSize, position: NPVM.NowPlayingMiniPlayerPosition?) {
        if miniPlayerContainerSize != size {                        // 0x1cdff14cc
            MCUI.nowPlayingLogger.log(level: .default, "Updating mini player container size: <w: \(size.width.description); h: \(size.height.description)>. animated: \(animated, privacy: .public).") // 0x1cdff1624
            miniPlayerContainerSize = size                          // 0x1cdff16e0
        }
        guard let position else { return }                          // 0x1cdff1754
        if miniPlayerPosition != position {                         // 0x1cdff1784
            MCUI.nowPlayingLogger.log(level: .default, "Updating mini player position: \(String(describing: position), privacy: .public). animated: \(animated, privacy: .public)") // 0x1cdff1890
            miniPlayerPosition = position                           // 0x1cdff1974
        }
    }
}
#endif

extension MCUI {
    // 0x1ce24c254; field descriptor order (see FRAME above)
    class NowPlayingViewController<Controller: NowPlayingController>: UIViewController {
        var nowPlayingController: Controller                                    // 0x1cded4bb4
        var uiHostingController: UIViewController?                              // 0x1cded4a94
        var collapsedVC: CollapsedTabAccessoryViewController?                   // 0x1cded4aa0
        var expandedVC: ExpandedViewController?                                 // 0x1cded4aac
        var subscriptions: Set<AnyCancellable>                                  // 0x1cded4ac0
        var routeObserver: NowPlayingRouteObserver                              // 0x1cded4ae8
        // 0x1cded4af4
        weak var delegate: (any NowPlayingViewControllerDelegate)?              // 0x1cded4b0c
        var contextMenuInteraction: UIContextMenuInteraction?                   // 0x1cded4b18
        lazy var geometryTrackingView: GeometryTrackingView = {                 // 0x1ce1b5df8
            let view = GeometryTrackingView(onGeometryChanged: { [weak self] geometryView in self?.fn_1ce1b5fa0(geometryView) })  // 0x1ce1b5e48..0x1ce1b5ee0
            view.isUserInteractionEnabled = false                               // 0x1ce1b5f20
            view.backgroundColor = .clear                                       // 0x1ce1b5f24..0x1ce1b5f48
            view.autoresizingMask = [.flexibleWidth, .flexibleHeight]           // 0x1ce1b5f54
            return view                                                         // 0x1ce1b5f68..0x1ce1b5f84
        }()
        weak var hostingViewController: UIViewController?                       // 0x1cded4b2c
        var deferredMiniPlayerChange: DeferredMiniPlayerChange<Controller>?     // 0x1cded4b48
        var dismissalCancellationAnimator: UIViewPropertyAnimator?              // 0x1cded4b54
        var videoFullscreenObserver: AnyCancellable?                            // 0x1cded4b60
        var backdropView: BackdropView?                                         // 0x1cded4b6c
        var tabBarSnapshot: UIView?                                             // 0x1cded4b78
        var miniPlayerSnapshotView: UIView?                                     // 0x1cded4b84
        lazy var tabBarBackground: UIVisualEffectView? = nil                    // 0x1cded4b90
        // UNREAD 0x1cded4ba8

        init(nowPlayingController: Controller) {
            uiHostingController = nil                                           // 0x1cded4a94
            collapsedVC = nil                                                   // 0x1cded4aa0
            expandedVC = nil                                                    // 0x1cded4aac
            subscriptions = []                                                  // 0x1cded4ac0
            routeObserver = NowPlayingRouteObserver()                           // 0x1cded4ae8
            // 0x1cded4af4
            contextMenuInteraction = nil                                       // 0x1cded4b18
            delegate = nil                                                      // 0x1cded4b0c
            // 0x1cded4b38
            hostingViewController = nil                                         // 0x1cded4b2c
            deferredMiniPlayerChange = nil                                      // 0x1cded4b48
            dismissalCancellationAnimator = nil                                 // 0x1cded4b54
            videoFullscreenObserver = nil                                       // 0x1cded4b60
            // UNREAD 0x1cded4b6c
            tabBarSnapshot = nil                                                // 0x1cded4b78
            miniPlayerSnapshotView = nil                                        // 0x1cded4b84
            tabBarBackground = nil                                              // 0x1cded4b90
            // UNREAD 0x1cded4ba8
            self.nowPlayingController = nowPlayingController                    // 0x1cded4bb4
            super.init(nibName: nil, bundle: nil)                               // 0x1cded4c14
            // UNREAD 0x1cded4c18
            // 0x1cded4da0
            // 0x1cded4e18
            // 0x1cded4eb4
            // 0x1cded50e8
            // 0x1cded5140
            // 0x1cded4c18
            let viewModel = nowPlayingController.viewModel
            // 0x1cded4c54
            let backgroundArtwork = unread_1cded4c58(viewModel, self)
            // 0x1cded4c80
            unread_1cdf5b094(backgroundArtwork)
            // 0x1cded4cac
            let statePublisher: AnyPublisher<UInt8, Never> = unread_1cded4cb8(viewModel)
            // 0x1cded4da0
            statePublisher
                .sink { [weak self] value in self?.fn_1ce1b4f9c(value) }
                .store(in: &subscriptions)
            // 0x1cded4e18
            unread_1cded4e18(viewModel)
            // 0x1cded4f8c
            statePublisher
                .receive(on: DispatchQueue.main)
                .sink { value in unread_1ce1c2b84(value) }
                .store(in: &subscriptions)
            // 0x1cded5124
            NotificationCenter.default
                .publisher(for: ._UIWindowSceneDidBeginLiveResize, object: nil)   // 0x1e0160dd0
                .receive(on: DispatchQueue.main)
                .sink { [weak self] notification in self?.fn_1ce1b51a8(notification) }
                .store(in: &subscriptions)
            // 0x1cded5330
            NotificationCenter.default
                .publisher(for: ._UIWindowSceneDidEndLiveResize, object: nil)   // 0x1e0160dd8
                .receive(on: DispatchQueue.main)
                .sink { [weak self] notification in self?.fn_1ce1b5404(notification) }
                .store(in: &subscriptions)
            // 0x1cded54f0
            _ = registerForTraitChanges([UITraitUserInterfaceStyle.self]) { [weak self] (_: UIViewController, previousTraitCollection: UITraitCollection) in
                self?.fn_1ce1b5660(previousTraitCollection)
            }
            // 0x1cded55c0
            _ = registerForTraitChanges([UITraitAccessibilityContrast.self]) { [weak self] (_: UIViewController, _: UITraitCollection) in
                self?.fn_1ce1c19c8()
            }
            unread_1cded5668(viewModel.artwork)
            // 0x1cded56c4
            _ = registerForTraitChanges([UITraitPreferredContentSizeCategory.self]) { [weak self] (_: UIViewController, _: UITraitCollection) in
                self?.fn_1ce1c1a8c()
            }
            // 0x1cded5744
            unread_1cded5764(viewModel.artwork)
            // 0x1cded5830
            unread_1cded5820()
        }

        // 0x1cdeec3b8
        override func loadView() {
            // 0x1cdeec438
            let passthroughView = PassthroughView()
            // 0x1cdeec460
            passthroughView.onWindowReceived = { [weak self] in
                // 0x1ce1c2d24
                self?.fn_1ce1b4094()
            }
            // 0x1cdeec484
            passthroughView.onWindowChanged = { [weak self] window in
                // 0x1ce1c2d30
                self?.fn_1ce1b6060(window)
            }
            // 0x1cdeec560
            view = passthroughView
            // 0x1cdeec564
            backdropView = unread_1cdeea6d4(nowPlayingController.viewModel)
        }

        // 0x1cdeed1f4
        // 0x1cdeec8b4
        override func viewDidLoad() {
            // 0x1cdeecb38
            super.viewDidLoad()
            // 0x1cdeecb3c
            let viewModel = nowPlayingController.viewModel
            // 0x1cdeecb78
            expandedVC = ExpandedViewController(windowProperties: viewModel.windowProperties)
            // 0x1cdeecba8
            let tabController = hostingViewController as? UITabBarController
            // 0x1cdeecbe8
            collapsedVC = CollapsedTabAccessoryViewController(windowProperties: viewModel.windowProperties, tabController: tabController, presentationViewModel: viewModel.presentation)
            // 0x1cdeeccd0
            addChild(collapsedVC!)
            // 0x1cdeeccec
            collapsedVC!.view.translatesAutoresizingMaskIntoConstraints = false
            // 0x1cdeecd2c
            view.addSubview(collapsedVC!.view)
            // 0x1cdeecd44
            collapsedVC!.didMove(toParent: self)
            // 0x1cdeece5c
            let rootView: EmptyView = { preconditionFailure("UNREAD 0x1cdfbfa54: root SwiftUI view (NowPlayingView + modifiers)") }()
            // 0x1cdeecee4
            let hostingController = UIHostingController(rootView: rootView)
            // 0x1cdeecef0
            hostingController.safeAreaRegions = .container
            // 0x1cdeecefc
            hostingController.view.backgroundColor = .clear
            // 0x1cdeecf40
            uiHostingController = hostingController
            // 0x1cdeecf64
            fn_1ce1b57ec(collapsedVC!)
            // 0x1cdeecf78
            preconditionFailure("UNREAD 0x1ce1b8e0c: self method, not ported")
            // UNREAD 0x1cdeecf98
            let statePublisher: AnyPublisher<UInt8, Never> = unread_1cdee4964(self) // 0x1cdeed000
            statePublisher // 0x1cdeed084
                .removeDuplicates() // 0x1cdeed084
                .sink { [weak self] value in unread_1ce1b5aa0(value, self, hostingController) } // 0x1cdeed134
                .store(in: &subscriptions) // 0x1cdeed184
        }

        // 0x1cdec7368
        override func viewDidLayoutSubviews() {
            // 0x1cdee7344
            super.viewDidLayoutSubviews()
            // 0x1cdee7348
            if let backdropView, backdropView.frame == .zero {
                // 0x1cdee737c
                let lifecycle = nowPlayingController.viewModel.lifecycle
                // 0x1cdee7428
                if lifecycle.transitionPhase == .collapsed {
                    // 0x1cdee7438
                    fn_1cdee76c8(false)
                }
            }
        }

        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }

        // 0x1cdeec340
        func fn_1cdeec340(_ removeTabBarSnapshot: Bool) {
            tabBarSnapshot?.removeFromSuperview()                    // 0x1cdeec358..0x1cdeec364
            if removeTabBarSnapshot { tabBarSnapshot = nil }          // 0x1cdeec368..0x1cdeec378
            miniPlayerSnapshotView?.removeFromSuperview()            // 0x1cdeec37c..0x1cdeec388
            miniPlayerSnapshotView = nil                             // 0x1cdeec38c..0x1cdeec398
        }

        // MARK: j64 getter 0x1ce1ba620  isMiniPlayerInstalled (used by every caller below)
        var isMiniPlayerInstalled: Bool {
            let vm = nowPlayingController.viewModel
            let presentation = vm.presentation
            let metrics = nowPlayingPresentationState()
            guard let layout = metrics.layout else {
                preconditionFailure("brk #1 at 0x1ce1ba75c")
            }
            switch layout {
            case .compact, .compactLandscape:
                return presentation.isMiniPlayerInstalled
            case .regular, .regularExtended:
                return false
            }
        }
        // 0x1ce1ba3cc
        func nowPlayingPresentationState() -> NPVM.DeviceMetrics {
            let windowProperties = nowPlayingController.viewModel.windowProperties
            if let stored = windowProperties.deviceMetrics {
                return stored
            }
            let view: UIView = geometryTrackingView
            var host = view
            if view.window == nil, let window = self.view.window {
                host = window
            }
            return port1cdf3f7f4(selfView: host, windowProperties: windowProperties)
        }
        // 0x1ce1b5fa0
        func fn_1ce1b5fa0(_ geometryView: UIView) {
            let controller = nowPlayingController                               // 0x1ce1b5fbc
            let viewModel = controller.viewModel                                // 0x1ce1b6008..0x1ce1b6024
            let windowProperties = viewModel.windowProperties                   // 0x1ce1b6030
            windowProperties.fn_1cdeb17a4(geometryView)                         // 0x1ce1b603c..0x1ce1b6040
        }
        // 0x1ce1ba13c
        func fn_1ce1ba13c(_ show: Bool) {
            guard let o = backdropView else { return }                                  // 0x1ce1ba160
            if isMiniPlayerInstalled {                                                  // 0x1ce1ba174
                fn_1cdee76c8(show)                                                // 0x1ce1ba180
                if show { o.fn_1ce18b308() } else { o.fn_1ce18b42c() }                  // 0x1ce1ba184..0x1ce1ba2d8
            } else if show {                                                            // 0x1ce1ba198
                UIView.performWithoutAnimation {                                        // 0x1ce1ba1a4..0x1ce1ba27c
                    o.fn_1ce18b308()                                                    // 0x1ce1c275c
                }
            }
        }
        // 0x1ce1b9f0c
        func fn_1ce1b9f0c() {
            let presentation = nowPlayingController.viewModel.presentation   // 0x1ce1b9f34..0x1ce1b9fa8
            if presentation.playerStyle == .fullScreen { return }            // 0x1ce1ba014..0x1ce1ba020
            if isMiniPlayerInstalled {                                       // 0x1ce1ba028..0x1ce1ba030
                let p = _UIPresentationControllerDefaultVisualStyleProvider.sharedInstance().defaultSheetMetrics()
                    .transitionSpringParametersHighSpeed(false)              // 0x1ce1ba03c..0x1ce1ba068
                let a = Animation.spring(response: p._response * 0.8, dampingFraction: p._dampingRatio, blendDuration: 0)  // 0x1ce1ba09c..0x1ce1ba0ac
                withAnimation(a) {                                           // 0x1ce1ba0d8, 0x1ce1c2780
                    nowPlayingController.viewModel.presentation.playerStyle = .fullScreen   // 0x1ce1bc668
                }
            } else {
                presentation.playerStyle = .fullScreen                       // 0x1ce1ba0e0..0x1ce1ba110
            }
        }

        // ===== AnimationController 0x1ce24c570 =====================================================================
        final class AnimationController: _UISheetAnimationController {
            var nowPlayingVC: NowPlayingViewController<Controller>               // field 0, cell 0x1e6368cc8 (strong: released by .cxx_destruct 0x1ce1bca08)
            var completionBlocks: [(Bool) -> Void] = []                          // field 1, cell 0x1e6368cd0 (bridgeObjectRelease in .cxx_destruct)
            var isPrepared: Bool = false                                         // field 2, cell 0x1e6368cd8
            // init() 0x1ce1bc9c8 -> reportUnimplementedInitializer("MediaCoreUI.AnimationController", "init()") (0x1ce1c2530)
            // 0x1ce1ba7f4
            init(nowPlayingVC: NowPlayingViewController<Controller>) {
                self.nowPlayingVC = nowPlayingVC
                super.init()
            }

            // interruptibleAnimatorForTransition: thunk 0x1ce1bbe1c -> Swift 0x1ce1bbc4c
            override func interruptibleAnimator(using transitionContext: UIViewControllerContextTransitioning) -> UIViewImplicitlyAnimating {
                prepare(using: transitionContext)                                // 0x1ce1bbc78 -> 0x1ce1bbcbc
                return super.interruptibleAnimator(using: transitionContext)     // 0x1ce1bbc90 objc_msgSendSuper2
            }

            // 0x1ce1bbcbc
            private func prepare(using transitionContext: UIViewControllerContextTransitioning) {
                guard !isPrepared else { return }                                // 0x1ce1bbd14
                // weak box of self (0x1ce1bbd38), generic payload box (0x1ce1bbd5c); block invoke 0x1ce1c264c -> body 0x1ce1bbe84
                addNoninteractiveAnimations { [weak self] in                     // 0x1ce1bbdf0
                    guard let self else { return }                               // weak slot +0x10 of the box, 0x1ce1bbec4..0x1ce1bbed4
                    let host = self.nowPlayingVC                                 // 0x1ce1bbed8..0x1ce1bbee4 (cell 0x1e6368cc8)
                    let reversed = self.isReversed                               // 0x1ce1bbef0
                    if !reversed {                                               // 0x1ce1bbefc
                        // key = *_UITransitionContextToViewControllerKey (GOT 0x1e0160a20 -> UIKitCore 0x1e05ecd58), 0x1ce1bbf00..0x1ce1bbf10
                        if let to = transitionContext.viewController(forKey: .to) {
                            if let npvc = to as? NowPlayingViewController<Controller> {     // swift_dynamicCastClass 0x1ce1bbf34
                                if npvc.isMiniPlayerInstalled {                  // 0x1ce1bbf40 (0x1ce1ba620)
                                    UIView.performWithoutAnimation {             // closure 0x1ce1c26ec, file line 0x414 col 0x38
                                        // UNREAD 0x1ce1b57ec
                                    }
                                } else {
                                    npvc.view?._setViewDelegateContentOverlayInsetsAreClean(false)   // 0x1ce1bc080..0x1ce1bc09c
                                }
                            }
                        }
                    }
                    if !transitionContext.isInteractive {                        // 0x1ce1bc0bc
                        host.fn_1ce1ba13c(!reversed)                         // 0x1ce1bc0c4
                    }
                    UIView.performWithoutAnimation {                             // closure 0x1ce1c2658, file line 0x438 col 0x30
                        host.unread_1ce1bc350()                                  // 0x1ce1bc350, see below
                    }
                    UIView.performWithoutAnimation {                             // closure 0x1ce1c26a0, file line 0x43f col 0x30
                        host.unread_1ce1bc3c4(reversed: reversed, ctx: transitionContext) // 0x1ce1bc3c4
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
                            nowPlayingVC.collapseToMiniBar(animated: true)             // 0x1ce1bc8d8
                        }
                    }
                }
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

// 0x1d0154b30
fileprivate func mcuiViewIgnoresTouchEvents(_ view: UIView) -> Bool { UIViewIgnoresTouchEvents(view) }

// 0x1d0178620
private let mcuiUIEnhancedLandscapeEnabled = privateSymbol("_UIEnhancedLandscapeEnabled", as: (@convention(c) () -> Bool).self)

// ===== Wave 7 Haiku micro-ports (Nov 16 2026). Pseudo-Swift / notes, gated.
// 0x1ce1ba75c (player style 4 path) = brk #1: Apple traps; nothing to port.
#if MCUI_UNREAD
// ---- 1ce1bfb68: viewWillTransitionToSize: withMutation on a model flag; coordinator animateAlongsideTransition(nil, completion:)
// Literal port of 0x1ce1bfb68 (MediaCoreUI):
//   -[NowPlayingViewController viewWillTransitionToSize:withTransitionCoordinator:]
// Source: scratchpad/d-1ce1bfb68.s (130 lines). Not compiled.
// Names below are placeholders for unread helpers, not Apple symbols.
// Swift convention in the asm: coordinator arrives in x0, self in x20 (swiftself), size in d0/d1.

import UIKit

extension NowPlayingViewController {

    func viewWillTransitionPort(to size: CGSize, with coordinator: UIViewControllerTransitionCoordinator) {
        // 0x1ce1bfb68-0x1ce1bfb74: prologue, frame 0xa0, saves d8/d9 and x19-x30
        // 0x1ce1bfb88-0x1ce1bfb8c: x22 = self (x20), x19 = coordinator (x0)
        // 0x1ce1bfb90-0x1ce1bfb94: v8 = size.height (d1), v9 = size.width (d0)
        // 0x1ce1bfb98-0x1ce1bfb9c: x0 = 0; bl 0x1cdeee0bc (UNREAD: superclass metadata accessor, not decoded)
        // 0x1ce1bfba0-0x1ce1bfbb8: [super viewWillTransitionToSize:size withTransitionCoordinator:coordinator]
        //                          objc_msgSendSuper2 with selector "viewWillTransitionToSize:withTransitionCoordinator:"
        super.viewWillTransition(to: size, with: coordinator)

        // 0x1ce1bfbc0-0x1ce1bfbe8: load self's method at vtable slot 0x70 (blraa, PAC-signed), result bool in w0
        // UNREAD 0x1ce1bfbc0 which method is at slot 0x70 (needs class vtable / symbol)
        // 0x1ce1bfbec: tbz w0,#0 -> 0x1ce1bfd4c (epilogue, return without animating)
        guard unreadSlot70Bool() else { return }

        // 0x1ce1bfbf0-0x1ce1bfbf8: x21 = self[offset from global 0x1e6368000+0xe20]
        // UNREAD 0x1ce1bfbf0 field name for that offset (the global symbol is named "dyld_v1", not decoded)
        let model = unreadSelfField()

        // 0x1ce1bfbfc-0x1ce1bfc0c: flag byte at model+0x10
        if model.flagByte10 & 1 != 0 {
            // 0x1ce1bfc04-0x1ce1bfc08: model+0x10 = 1
            model.flagByte10 = 1
            // 0x1ce1bfc0c: b 0x1ce1bfcac (skip the mutation, go straight to animation)
        } else {
            // 0x1ce1bfc10-0x1ce1bfc18: x23 = swift_getKeyPath(pattern 0x1ce217000+0xb58)
            // UNREAD 0x1ce217000+0xb58 keypath pattern: property name not decoded, so "windowProperties" is NOT confirmed here
            let keyPath = unreadKeyPath()

            // 0x1ce1bfc20-0x1ce1bfc20: spill model to [sp+0x10]
            // 0x1ce1bfc24-0x1ce1bfc28: w8 = 1, strb to [sp+0x18] (a Bool in the closure/inout context; use UNREAD)
            // 0x1ce1bfc2c-0x1ce1bfc34: x20 = model + offset (global 0x1e7911000+0x7b0) = address of the Observation registrar
            // UNREAD 0x1e7911000+0x7b0 registrar field name not decoded
            // 0x1ce1bfc38-0x1ce1bfc38: spill model to [sp+0x38]
            // 0x1ce1bfc3c-0x1ce1bfc6c: x0 = metadata 0x1e7911000+0x7a8, x1 = PAC fn 0x1cdeb0e54,
            //                           x2 = PAC fn 0x1ce1f97a8, bl 0x1cdeb0dfc -> x5 (UNREAD: witness/conformance lookup)
            // 0x1ce1bfc74-0x1ce1bfca4: x8 = metadata 0x1e0169000+0x430; x2 = PAC closure 0x1cdfaf9bc (mutation body);
            //                          x0 = &[sp+0x38] (model, indirect); x1 = keyPath; x3 = sp; x4 = x8+8
            //                          bl ObservationRegistrar.withMutation(of:keyPath:_:)
            // UNREAD 0x1cdfaf9bc mutation closure body: not decoded, so the values it writes are NOT known
            unreadWithMutation(of: model, keyPath: keyPath) { /* UNREAD 0x1cdfaf9bc */ }

            // 0x1ce1bfca8: release keyPath (bl 0x1d013ff60, swift_release x23)
        }

        // 0x1ce1bfcac-0x1ce1bfcb8: heap closure context, 0x18 bytes (0x1ee6b9000+0x768), x22 (self) stored at +0x10
        // 0x1ce1bfcc0-0x1ce1bfcd4: closure fn 0x1ce1c1000+0x6f0 (PAC) stored with the context at [sp+0x20]/[sp+0x28]
        // 0x1ce1bfcd8-0x1ce1bfd18: stack block: isa __NSStackBlock__, flags from 0x1ce1eb000+0x58,
        //                          invoke 0x1ce0b2000+0x1fc, descriptor 0x1ee6b9000+0x780
        // 0x1ce1bfd20-0x1ce1bfd2c: __Block_copy -> heap block; retain self (objc_retain x22); release context
        // UNREAD 0x1ce1c1000+0x6f0 completion closure body: not decoded, so what runs after the transition is NOT known
        let completion: (UIViewControllerTransitionCoordinatorContext) -> Void = { _ in
            unreadCompletionBody(self)
        }

        // 0x1ce1bfd34-0x1ce1bfd40: [coordinator animateAlongsideTransition:nil completion:block]
        //                          x2 = 0 -> animation is nil (NO alongside-animation block);
        //                          x3 = block -> completion is the closure above
        coordinator.animate(alongsideTransition: nil, completion: completion)

        // 0x1ce1bfd44-0x1ce1bfd48: Block_release
        // 0x1ce1bfd4c-0x1ce1bfd64: epilogue, retab
    }

    // Placeholders for UNREAD parts. Each one must be replaced by a decode, not by a guess.
    private func unreadSlot70Bool() -> Bool { fatalError("UNREAD 0x1ce1bfbc0") }
    private func unreadSelfField() -> UnreadModel { fatalError("UNREAD 0x1ce1bfbf0") }
    private func unreadKeyPath() -> AnyKeyPath { fatalError("UNREAD 0x1ce1bfc10") }
    private func unreadWithMutation(of model: UnreadModel, keyPath: AnyKeyPath, _ body: () -> Void) { fatalError("UNREAD 0x1ce1bfc74") }
    private func unreadCompletionBody(_ vc: NowPlayingViewController) { fatalError("UNREAD 0x1ce1c1000+0x6f0") }
}

// UNREAD model type: the class at x21 holds a flag byte at +0x10 and an Observation registrar.
// Name and layout not decoded from this function alone.
final class UnreadModel {
    var flagByte10: UInt8 = 0
}
// ---- 1ce1be690: viewDidLoad: Observations over a self property (windowProperties?) in a MainActor Task, stored as AnyCancellable
// Port of MediaCoreUI NowPlayingViewController.viewDidLoad, tail 0x1ce1be834 .. 0x1ce1bebf0 (end).
// Source: d-1ce1be690.s (arm64e). Head 0x1ce1be690 .. 0x1ce1be830 is out of scope here.
// Rules: every line group is tagged with its addresses. Symbols not resolved in the dump are
// UNREAD and stubbed, never inferred. Items marked "inferred" follow from standard ABI layout
// (value witness table slots, swift_task_create signature) and are not verified in this dump.

import Combine
import Observation
import UIKit

extension NowPlayingViewController {

    // 0x1ce1be834 - 0x1ce1be844
    // bl registerForTraitChanges(_:handler:) with
    //   x0 = x19 = [any UITraitDefinition.Type] array {UITraitAccessibilityContrast}
    //        (box 0x30 bytes: q0 at +0x10 from 0x1ce1e8ed0, metatype at +0x20, witness table at +0x28)
    //   x1 = handler fn 0x1ce1c1000+0x6ec, x2 = 0 (no context), x3 = self (Self generic)
    // Result x20 is released after the call; x19 (array) is released.
    func portRegisterTraitChanges() {
        _ = registerForTraitChanges([UITraitAccessibilityContrast.self]) { (_: NowPlayingViewController, _: UITraitCollection) in
            // UNREAD 0x1ce1c1000+0x6ec: handler body was not read.
        }
    }

    // 0x1ce1be848 - 0x1ce1be850
    // x24 = self[fieldOffset], fieldOffset loaded from global 0x1e6368000+0xe20.
    // UNREAD: which stored property this is. The task text says windowProperties; the dump does not
    // resolve the field offset symbol, so the name is not confirmed here.
    //
    // 0x1ce1be854 - 0x1ce1be864
    // x20 = MainActor metadata ($sScMMa). x19 = MainActor.shared. swift_retain(x24).
    //
    // 0x1ce1be86c - 0x1ce1be88c
    // alloc 0x28 box = observationsCtx { [+0x10] = MainActor.shared, [+0x18] = x22 (UNREAD type at
    // 0x1e0169000+0xc68), [+0x20] = x24 (the self property above) }.
    //
    // 0x1ce1be88c - 0x1ce1be8c4
    // Observations.init(_:) call: x0 = closure fn 0x1ce1c1000+0x718 (pacia), x1 = observationsCtx,
    // x2 = UNREAD metadata at 0x1e0169000+0x560, x3 = UNREAD at 0x1e0168000+0xaf0,
    // x4 = UNREAD at 0x1e0168000+0xb20, sret x8 = x28 (observations value buffer).
    // UNREAD 0x1ce1c1000+0x718: the tracking closure body was not read.
    //
    // 0x1ce1be8c8 - 0x1ce1be8ec
    // alloc 0x18 box weakSelfBox. swift_unknownObjectWeakInit(&weakSelfBox+0x10, self).
    // weakSelfBox is held in x24 for the rest of the function (weak capture of self).
    //
    // 0x1ce1be8ec - 0x1ce1be910
    // Copy observations value x28 -> x27 via value witness slot 0x10 (inferred: initializeWithCopy).
    // Save x28 at [x29-0xb8] for destroy at the end. swift_retain(x24).

    // 0x1ce1be914 - 0x1ce1be934
    // x19 = MainActor.shared. x20 = payload offset (aligned by VWT alignment mask at +0x50),
    // x28 = aligned total size of task context.
    //
    // 0x1ce1be934 - 0x1ce1be950
    // alloc task context (box 0x808, size x28+8) = taskCtx. [+0x10] = MainActor.shared, [+0x18] = x22.
    //
    // 0x1ce1be950 - 0x1ce1be978
    // Move observations value x27 -> taskCtx+x20 via VWT slot 0x20 (inferred: initializeWithTake).
    // taskCtx[+x28] = weakSelfBox (x24). So taskCtx = { MainActor executor, type, observations, weakSelf }.

    // 0x1ce1be97c - 0x1ce1be998
    // x27 = self + fieldOffset (UNREAD global 0x1e6368000+0xdf0, name not resolved).
    // swift_beginAccess(x27, flags 0x21, nil). Exclusive access held until endAccess at 0x1ce1bebb8.

    // 0x1ce1be99c - 0x1ce1be9d0
    // x20 = UNREAD metadata via $sScPMa (a _Concurrency protocol type, name not resolved). x28 = its VWT.

    // 0x1ce1be9d4 - 0x1ce1be9f0
    // call VWT slot 0x38 on x23 with (x0 = x23, w1 = 1, w2 = 1, x3 = x20).
    // UNREAD: operation (slot 0x38 call with these args was not identified).

    // 0x1ce1be9f4 - 0x1ce1bea08
    // x19 = taskCtx[+0x10] (MainActor.shared), x22 = taskCtx[+0x18].
    //
    // 0x1ce1bea0c - 0x1ce1bea24
    // box30 = { [+0x10] = x19, [+0x18] = x22, [+0x20] = fn 0x1ce217000+0xbc8 (pacda),
    //           [+0x28] = taskCtx }.
    // UNREAD 0x1ce217000+0xbc8: body of this closure was not read.

    // 0x1ce1bea28 - 0x1ce1bea44
    // call VWT slot 0x30 on x23 with (x0 = x23, w1 = 1, x2 = x20). Result x20.
    // UNREAD: operation. Compared with 1 below.

    // 0x1ce1bea48 - 0x1ce1bea58
    // swift_unknownObjectRetain(x19), swift_retain(x25). If result == 1 take path A, else path B.

    // Path A, 0x1ce1bea5c - 0x1ce1beab0 (result == 1)
    // w28 = 0x1c00 (task create flags base, meaning UNREAD).
    // If x19 != nil: x23 = type of x19 via swift_getObjectType; swift_unownedExecutor getter
    //   ($sScA15unownedExecutorScevgTj) on MainActor -> (x20, x22) executor pair.
    // Else x20 = x22 = 0.
    //
    // Path B, 0x1ce1beab4 - 0x1ce1beac8 (result != 1)
    // x20 = [x29-0xa8]. call $sScP8rawValues5UInt8Vvg (RawRepresentable.rawValue, UInt8).
    // w28 = 0x1c00 | rawValue (low 8 bits, bfxil).
    // Argument registers for the rawValue call were not traced, so the operand is UNREAD.
    // If x19 != nil go back to path A's executor fetch; else x20 = x22 = 0.

    // 0x1ce1bead0 - 0x1ce1beae4
    // box20 = alloc 0x20 box { [+0x10] = fn 0x1ce217000+0xbd8 (pacda), [+0x18] = box30 }.
    // UNREAD 0x1ce217000+0xbd8: body was not read.

    // 0x1ce1beae8 - 0x1ce1beb14
    // options x1 = 0 if (x20|x22)==0, else stack record {0, 0, x20, x22} at x29-0x98 (executor preference).
    //
    // 0x1ce1beb18 - 0x1ce1beb3c
    // swift_task_create(x0 = w28 flags, x1 = options, x2 = resultType (UNREAD: [0x1e0169000+0x430]+8),
    //                   x3 = fn 0x1ce217000+0xbe0 (pacia), x4 = box20) -> Task in x19.
    // UNREAD 0x1ce217000+0xbe0: task entry body was not read.

    // 0x1ce1beb44 - 0x1ce1beb58
    // UNREAD: call 0x1cdebd834 with x0 = [x29-0xa8] (stack buffer from the head) and
    // type args 0x1e7913000+0x7e0 / 0x1ce1f3000+0xfb0. Operation not identified.

    // 0x1ce1beb5c - 0x1ce1beb90
    // AnyCancellable: class metadata $s7Combine14AnyCancellableCMa -> instance size (w1 = [+0x30], w2 = [+0x34]).
    // alloc object x20. swift_retain(task x19).
    // cancel closure = { fn 0x1cdf5f000+0x538 (pacia), ctx = task }.
    // UNREAD 0x1cdf5f000+0x538: closure body not read (name suggests a task cancel, not verified).
    // AnyCancellable.init(_ cancel:) (fc, self = x20) -> AnyCancellable in x1.

    // 0x1ce1beb94 - 0x1ce1beba4
    // UNREAD: outlined helper 0x1ce074d08 with x0 = &temp(x29-0xa0), x1 = AnyCancellable, x20 = x27
    // (the field address from 0x1ce1be97c). Its store/release semantics were not read.
    // swift_release(task x19), swift_release(x25).
    //
    // 0x1ce1beba8 - 0x1ce1bebb0
    // swift_release(x8 = old temp at x29-0xa0).

    // 0x1ce1bebb4 - 0x1ce1bebb8
    // swift_endAccess(x29-0x78). Exclusive access on the field from 0x1ce1be97c ends.

    // 0x1ce1bebbc - 0x1ce1bebd0
    // destroy observations temp: VWT slot 0x8 (inferred: destroy) on (x28 at x29-0xb8, x23 at x29-0xb0).
    // swift_release(x24 = weakSelfBox).

    // 0x1ce1bebd4 - 0x1ce1bebf0
    // Epilogue. Function returns.
}

// Storage summary (from the dump, not from names):
// - The Task is created by swift_task_create (0x1ce1beb3c). Its handle x19 goes only into a
//   Combine.AnyCancellable (0x1ce1beb5c), whose cancel closure captures the task.
// - The AnyCancellable is passed to outlined helper 0x1ce074d08 with the field address from
//   0x1ce1be97c under swift_beginAccess. Which property that is remains UNREAD.
// - The Observations value is copied into the task context (taskCtx), along with a weak box for self.
// ---- 1ce1b4094: unnamed method (~900 instr): weak delegate, view.window guards, AX invert-colors log. PARTIAL
// Partial literal port of MediaCoreUI 0x1ce1b4094 (arm64). Not built, not verified.
// Method name UNREAD: no selector or symbol for the enclosing method appears in the
// disassembly. The only text evidence is the log string at 0x1ce1b4620 (AX invert-colors
// suppression set-up, window lookup). Lifecycle selector is not confirmed: no
// viewWillAppear/viewDidLoad msgSend appears; msgSends present are view, window, traitCollection.

import os
import UIKit
import Combine
import Observation

extension UNREAD_ENCLOSING_TYPE {
    func UNREAD_0x1ce1b4094() {
        // 0x1ce1b40f8-0x1ce1b4180: Logger metadata; logger global via once-accessor 0x1cdeb0b54.
        // UNREAD: which Logger instance (subsystem/category globals 0x1e7913000+0x7e0, 0x1e790d000+0x2a8, 0x1e7926000+0x7a0).
        let logger: Logger = UNREAD_logger

        // 0x1ce1b42d0-0x1ce1b42e0: weak load of self's weak ref (ivar offset global 0x1e790e000+0xa88).
        // UNREAD: name and type of the weak property.
        // nil -> error path 0x1ce1b4620 (see logNoWindow below).
        guard let weakRef = UNREAD_weakRef else { logNoWindow(logger); return }

        // 0x1ce1b42e8-0x1ce1b42fc: weakRef.view (msgSend:view); nil -> brk trap (IUO force unwrap).
        let view = weakRef.view!

        // 0x1ce1b4300-0x1ce1b4318: view.window (msgSend:window); nil -> error path.
        guard let window = view.window else { logNoWindow(logger); return }

        // 0x1ce1b431c-0x1ce1b4338: window kept; self ivar 0xa90 read (ivar offset global 0x1e790e000+0xa90).
        // UNREAD: name and type of ivar 0xa90, and what metadata field 0x50 of self's isa holds.
        let ivarA = UNREAD_ivar_a90

        // 0x1ce1b4340-0x1ce1b4370: UNREAD method call through witness/vtable on self's metadata (blraa, key 0x3906).
        // 0x1ce1b4374-0x1ce1b4390: UNREAD result fields loaded from returned object (field 0x28, cls dyld_v1).

        // 0x1ce1b4394-0x1ce1b43b8: MainActor.shared (ScM6shared) captured into a box; UNREAD box contents beyond that.

        // 0x1ce1b43c0-0x1ce1b4400: UNREAD ivar/closure capture setup (adrp 0x1e0167000/0x1e0168000 cls globals).
        // 0x1ce1b4400: Observation.Observations(_:) init (symbol $s11Observation12ObservationsVyACyxq_GxyYbq_YKYAccfC) on UNREAD closure.

        // 0x1ce1b4418-0x1ce1b4430: weak-init of a box (swift_unknownObjectWeakInit) holding UNREAD object.

        // 0x1ce1b4444-0x1ce1b4470: UNREAD call via blraa (key 0xe3ba) with window and UNREAD arg; then MainActor.shared again.

        // 0x1ce1b4474-0x1ce1b44e8: UNREAD allocation sized from ivar 0x50 of self (ldrb w9,[x25,#0x50]); offset math only, no names.

        // 0x1ce1b44ec-0x1ce1b4514: UNREAD call via blraa key 0x48d8; result stored into allocated box at offset x20.

        // 0x1ce1b4518-0x1ce1b4538: swift_beginAccess (exclusive, 0x21) on UNREAD global at 0x1e790e000+0x7d0.

        // 0x1ce1b453c-0x1ce1b4580: UNREAD call via blraa key 0xa0d1 on UNREAD protocol witness.

        // 0x1ce1b45a0-0x1ce1b4600: UNREAD closure context alloc (size 0x30); UNREAD call via key 0x60f0 returns result in x20.

        // 0x1ce1b4604-0x1ce1b4614: unownedObject retain; if result == 1 -> goto 0x1ce1b4708 (UNREAD branch body), else set w8 = 0x1c00.

        // 0x1ce1b4620-0x1ce1b46e8 (error path, shared by both nil guards): log at error level.
        // Message literal confirmed from 0x1ce278000+0x9c0. Level .error confirmed (_$sSo13os_log_type_ta0A0E5errorABvgZ).
        // Default privacy and format string 0x1cdeaa000 not inspected; Logger.error used as the equivalent.

        // 0x1ce1b4708-0x1ce1b4720: UNREAD path (cmp w20 #1 failed), rawValue-based value via $sScP8rawValues5UInt8Vvg.

        // 0x1ce1b4720-0x1ce1b4768: UNREAD if-branch on x25: getObjectType, unownedExecutor (ScA15unownedExecutor).
        // Unresolved: which object x25 is at this point.

        // 0x1ce1b4774-0x1ce1b4840: swift_task_create (Task) with UNREAD closure; AnyCancellable(_ cancel:) (Combine) wraps the task; then released.
        // UNREAD: task closure body and what the AnyCancellable is stored into.

        // 0x1ce1b4844-0x1ce1b48a8: UNREAD call $s7Combine14AnyCancellable etc.; endAccess on [x29-0x70].
        // Note: 0x1ce1c14b4 and 0x1ce1c08ac are UNREAD local functions.

        // 0x1ce1b48b8-0x1ce1b48d0: UNREAD call 0x1ce1c14b4 with (ivar 0x70, self-derived object).
        // 0x1ce1b48d8-0x1ce1b4920: UNREAD call 0x1ce1c08ac; allocate 0x40 box; UITraitUserInterfaceStyle and UITraitAccessibilityContrast metadata stored at +0x20 and +0x30.
        // UITraitUserInterfaceStyle.self, UITraitAccessibilityContrast.self are the trait types of registerForTraitChanges below.

        // 0x1ce1b4938-0x1ce1b4994: window.registerForTraitChanges([UITraitUserInterfaceStyle.self, UITraitAccessibilityContrast.self]) { handler }.
        // UNREAD: handler closure at 0x1ce1c2000+0xe9c; its body is not read.

        // 0x1ce1b49a4-0x1ce1b49c4: window.traitCollection (msgSend:traitCollection); passed to UNREAD 0x1ce1c0948.

        // 0x1ce1b49c8-0x1ce1b4a08: UNREAD 0x1ce1b49f0 path: blraa key 0x... on x8 (x23), result field 0x48, field 0x70 loaded.

        // 0x1ce1b4a10-0x1ce1b4a58: UNREAD Combine publisher construction via 0x1cdebcc50 (publisher from field 0x70).

        // 0x1ce1b4a58-0x1ce1b4a80: Publisher.sink(receiveValue:) (Combine, Never failure) with UNREAD closure at 0x1ce1c2000+0xea4.

        // 0x1ce1b4a94-0x1ce1b4aac: swift_beginAccess on UNREAD ivar (x25); AnyCancellable.store(in: &set) (Combine $s7Combine14AnyCancellableC5store2in).

        // 0x1ce1b4ac4-0x1ce1b4b74: MainActor.shared; Observation.Observations(_:) again on UNREAD closure; weak-init UNREAD box.

        // 0x1ce1b4b78-0x1ce1b4bd4: UNREAD array/box construction (swift_allocObject 0x258) and UNREAD call via key 0x... on UNREAD object.

        // 0x1ce1b4bd8-0x1ce1b4c20: swift_beginAccess on UNREAD ivar; UNREAD call via blraa with exclusive flag 0x21.

        // 0x1ce1b4c24-0x1ce1b4c80: UNREAD closure context (size 0x30, 0x280 metadata); UNREAD call via key 0x60f0; swift_unknownObjectRetain.

        // 0x1ce1b4c88-0x1ce1b4ce8: UNREAD branch: if result == 1, getObjectType/unownedExecutor on x25; else rawValue of x27.

        // 0x1ce1b4cec-0x1ce1b4d74: UNREAD box (0x2a8 metadata, 0x20 size), swift_task_create (Task) with UNREAD closure; wrapped in AnyCancellable.

        // 0x1ce1b4d78-0x1ce1b4de4: UNREAD cleanup: releases and endAccess on the UNREAD ivar.

        // 0x1ce1b4df4-0x1ce1b4e0c: UNREAD protocol call via blraa key 0x4f8 on x0 (ivar 0xd0) with arg x20 (ivar 0xc0).

        // 0x1ce1b4e10-0x1ce1b4e24: UNREAD second protocol call via blraa key 0x4f8 on x0 (ivar 0xd8) with arg x20.

        // 0x1ce1b4e28: epilogue (shared return point for all paths).
    }

    // 0x1ce1b4620-0x1ce1b46e8 (error path), shared by both nil guards above.
    private func logNoWindow(_ logger: Logger) {
        logger.error("Unable set up AX invert colors suppression because no window was found.")
    }
}

// 0x1ce1b4e6c-0x1ce1b4ec4 (separate function, not part of this port): UNREAD, see below.
// UNREAD 0x1ce1b4e6c: weak load at self+0x10 then call to UNREAD 0x1ce1b6060.
// Not ported. Only the call to 0x1ce1b6060 is known, and that function is UNREAD.
// ---- 1cded4854: designated init: field initial values by raw offset, super.init(nibName: nil, bundle: nil); rest PARTIAL
// Partial literal port of MediaCoreUI 0x1cded4854, NowPlayingViewController designated init.
// Field names UNREAD: the .s only has raw offset constants, no field-descriptor names.
// Keys below are the .s constant (page+slot), not resolved offsets.
import UIKit
import Combine

final class NowPlayingViewController: UIViewController {
    // Stored properties in .s store order. Initial values only.
    var f_0x898: AnyObject? = nil                 // 0x1cded4a94 nil
    var f_0x880: AnyObject? = nil                 // 0x1cded4aa4 nil
    var f_0x888: AnyObject? = nil                 // 0x1cded4ab0 nil
    var f_0x7d0: AnyObject? = nil                 // 0x1cded4ab8 = value from 0x1e0169000[0x458] (UNREAD what object)
    var f_0x7d8: AnyObject? = nil                 // 0x1cded4ae8 = result of 0x1cded5a74 (UNREAD)
    var f_0x790: AnyObject? = nil                 // 0x1cded4af4 nil
    var f_0x788_weak: AnyObject? = nil            // 0x1cded4b0c weak nil, plus str xzr at +8 (UNREAD why)
    var f_0x7c0: AnyObject? = nil                 // 0x1cded4b18 nil
    var f_0xa88_weak: AnyObject? = nil            // 0x1cded4b2c weak nil
    var f_0xb90: AnyObject? = nil                 // 0x1cded4b3c nil (page 0x1e6368000)
    var f_0xb98_u16: UInt16 = 2                   // 0x1cded4b48 strh 2
    var f_0x7b0: AnyObject? = nil                 // 0x1cded4b54 nil
    var f_0x7b8: AnyObject? = nil                 // 0x1cded4b60 nil
    var f_0x8a0: AnyObject? = nil                 // 0x1cded4b6c nil
    var f_0x7c8: AnyObject? = nil                 // 0x1cded4b78 nil
    var f_0xaa0: AnyObject? = nil                 // 0x1cded4b84 nil
    var f_0x7a8: AnyObject? = nil                 // 0x1cded4b90 nil
    var f_0x7a0_block: (UInt64, UInt64, UInt64, UInt64, UInt64) = (0, 0, 0, 0, 0) // 0x1cded4b9c-4ba8: 40 bytes zeroed; which field UNREAD
    var f_0xa90: UnsafeRawPointer? = nil          // 0x1cded4bb4 = entry arg x0 (x24). Meaning UNREAD

    init(nibName: String?, bundle: Bundle?) { // 0x1cded4854 entry; arg meaning UNREAD, Swift param names UNREAD
        // 0x1cded4bb8-4bec: UNREAD (isa-masked metadata field 0x50/0x58, call 0x1cded4738)
        // 0x1cded4bf0-4c14: super.init(nibName: nil, bundle: nil) via objc_msgSendSuper2 (selector from 0x1f5d1a000+0xa58)
        super.init(nibName: nil, bundle: nil)
        // 0x1cded4c18-4c58: UNREAD (vtable call on x26 metadata, 0x1cdf5b094, 0x1cdebcc50)
        // 0x1cded4c60-4c74: UNREAD (store 0x1ee6b9000+0x720 at ctx+0x20, weak assign to ctx+0x18)
        // 0x1cded4c7c-4cf4: UNREAD (Combine sink, AnyCancellable store, weak-init of 0x1cded4cf0 box)
        // 0x1cded4cf8-4da4: UNREAD (sink closure box 0x1ee6b9000+0xee8/0xf10/0xf38 etc., 0x1cdebcc50)
        // 0x1cded4db0-4de8: UNREAD (AnyCancellable store at 0x1e... +0x7d0 via exclusive access; field name UNREAD)
        // 0x1cded4e18-4e98: UNREAD (Observation registrar access, keypath 0x1e7913000 + 0xdb0)
        // 0x1cded4eb4-4fa4: UNREAD (DispatchQueue.main receive(on:options:) chain, 0x1cdebd834)
        // 0x1cded4fb0-5090: UNREAD (sink box, AnyCancellable store)
        // 0x1cded50e8-5130: UNREAD (NSNotificationCenter.default.publisher, name from 0x1e0160000+0xdd0)
        // 0x1cded5140-5230: UNREAD (second notification publisher, name from 0x1e0160000+0xdd8)
        // 0x1cded5330-54ec: UNREAD (third notification publisher chain, store in AnyCancellable)
        // 0x1cded54f0-5598: UNREAD (registerForTraitChanges with UITraitUserInterfaceStyle, handler box UNREAD)
        // 0x1cded55c0-5640: UNREAD (registerForTraitChanges with UITraitAccessibilityContrast)
        // 0x1cded56c4-5730: UNREAD (registerForTraitChanges with UITraitPreferredContentSizeCategory)
        // 0x1cded5744-5860: UNREAD (initial trait reads, 0x1cded617c, 0x1cdeec1e4)
        // 0x1cded5830-58ac: UNREAD (stack keypath array, swift_arrayDestroy)
        // 0x1cded58b0-58d0: epilogue, not a port
    }
}
// ---- 1cdf3f7f4: fills window-properties struct from a view: bounds, safeAreaInsets, mode byte. NOTE f00 placeholder = bounds.width (mov v10,v9 @0x1cdf3fa4c)
// Literal port of MediaCoreUI 0x1cdf3f7f4 (arm64). Source: d-1cdf3f7f4.s (219 lines).
// NOT compiled. Unknown callees are injected as parameters or marked UNREAD.
//
// Entry: x0 = receiver (sent bounds, window, safeAreaInsets, effectiveUserInterfaceLayoutDirection),
//        x1 = vm (windowProperties, kept in x21), x8 = sret result (kept in x19).
//        Entry d0-d3 are not read.
//
// msgSend notes, in call order:
//   self.bounds                     CGRect; width -> d9, height -> d8
//   self.window                     nil-check, then .screen (called twice)
//   screen.nativeScale              -> d11 (default 1.0)
//   screen.scale                    -> d10 (default 1.0)
//   UITraitCollection.currentTraitCollection.horizontalSizeClass -> x23 (used only in enhanced-off branch)
//   UIDevice.currentDevice.userInterfaceIdiom                    -> x24 (used only in enhanced-off branch)
//   __UIEnhancedLandscapeEnabled()  C bool (injected here)
//   CGSize.aspectRatio              MediaCoreUI getter, body UNREAD (0x1cdeacd2c)
//   self.safeAreaInsets             top -> d11, left -> d12, bottom -> [sp+0], right -> d13
//   self.effectiveUserInterfaceLayoutDirection -> x23 (overwrites horizontalSizeClass)
//   vm registrar access (keyPath via _swift_getKeyPath), then tracked read vm+0x18 (Double)
//   CGRectGetMinY x2, CGRectGetMaxY x1
//   Retain/release pairs around window, screen, traitCollection, device, and self: not ported.
//
// Result written at x19 (sret), layout from the stp/strb stores:
//   +0x00 Double  bounds.width (d10 copy, taken before d9 is reused)
//   +0x08 Double  bounds.height (d8)
//   +0x10 UInt8   0
//   +0x11 UInt8   mode w25 (0..3)
//   +0x18 Double  d9
//   +0x20 Double  d15
//   +0x28 Double  d14 + max(8, bounds.h - maxY(C)) - bottomInset
//   +0x30 Double  d13
//   +0x38 UInt8   w22 (UNREAD 0x1cdf40404 result)

import UIKit

#endif // wave 7

#if MCUI_UNREAD
extension NowPlayingViewController {
    init(nowPlayingController: NowPlayingControllerRef) { // 0x1cded4854
        let selfRef = self // 0x1cded4878
        let controllerArg = nowPlayingController // 0x1cded487c
        let selfMetatype = swiftGetObjectType(selfRef) // 0x1cded4884
        let selfIsa = loadWord(selfRef, 0) // 0x1cded4890
        let pointerAuthMask = loadWord(loadGlobalPointer(0x1e0169000 + 0x4c8), 0) // 0x1cded489c
        let publisherMetatype = NSNotificationCenterPublisherMetadata(0) // 0x1cded48a4
        // UNREAD 0x1cded4930
        // UNREAD 0x1cded49bc
        let genericMetadata3 = call_1cdeb0b54(0x1e790d000 + 0x1a0, 0x1ce217000 + 0xda0) // 0x1cded4a0c
        storeNil(selfRef, slot_1e790e898) // 0x1cded4a94
        storeNil(selfRef, slot_1e790e880) // 0x1cded4aa0
        storeNil(selfRef, slot_1e790e888) // 0x1cded4aac
        storeWord(selfRef, slot_1e790e7d0, loadGlobalPointer(0x1e0169458)) // 0x1cded4ac0
        let helperSlot = slot_1e790e7d8 // 0x1cded4ac8
        // UNREAD 0x1cded4ad0
        let helperObject = swiftAllocObject(helperMetatype, helperMetatype.instanceSize, helperMetatype.alignMask) // 0x1cded4adc
        // UNREAD 0x1cded4ae4
        storeWord(selfRef, helperSlot, helperInitResult) // 0x1cded4ae8
        storeNil(selfRef, slot_1e790e790) // 0x1cded4af4
        zeroWord(selfRef, slot_1e790e788 + 8) // 0x1cded4b04
        weakInitNil(selfRef, slot_1e790e788) // 0x1cded4b0c
        storeNil(selfRef, slot_1e790e7c0) // 0x1cded4b18
        weakInitNil(selfRef, slot_1e790ea88) // 0x1cded4b2c
        storeNil(selfRef, slot_1e6368b90) // 0x1cded4b38
        storeInt16(selfRef, slot_1e6368b98, 2) // 0x1cded4b48
        storeNil(selfRef, slot_1e790e7b0) // 0x1cded4b54
        storeNil(selfRef, slot_1e790e7b8) // 0x1cded4b60
        storeNil(selfRef, slot_1e790e8a0) // 0x1cded4b6c
        storeNil(selfRef, slot_1e790e7c8) // 0x1cded4b78
        storeNil(selfRef, slot_1e790eaa0) // 0x1cded4b84
        storeNil(selfRef, slot_1e790e7a8) // 0x1cded4b90
        zeroBytes(selfRef, slot_1e790e7a0, 40) // 0x1cded4ba4
        storeWord(selfRef, slot_1e790ea90, controllerArg) // 0x1cded4bb4
        let genericFieldA = loadWord(authMetadata(selfIsa & pointerAuthMask), 0x50) // 0x1cded4bc8
        let genericFieldB = loadWord(authMetadata(selfIsa & pointerAuthMask), 0x58) // 0x1cded4bdc
        let controllerViewControllerMetadata = call_1cded4738(0, genericFieldA, genericFieldB) // 0x1cded4be8
        let superInfo = ObjCSuperInfo(receiver: selfRef, superclass: superclassFromGenerics) // 0x1cded4bf0
        let initSelector = "initWithNibName:bundle:" // 0x1cded4bf8
        super.init(nibName: nil, bundle: nil) // 0x1cded4c14
        let witnessFunction = loadWord(genericFieldB, 0x28) // 0x1cded4c1c
        let selfAfterSuperInit = self // 0x1cded4c28
        let controllerHolder = controllerArg // 0x1cded4c2c
        // UNREAD 0x1cded4c40
        let witnessResult = witnessCallResult // 0x1cded4c50
        let closureContext = loadWord(witnessResult, 0x50) // 0x1cded4c54
        storeWord(closureContext, 0x20, codeAddress_1ee6b9720) // 0x1cded4c68
        let subscriberSlot = closureContext + 0x18 // 0x1cded4c6c
        let subscriberOwner = selfAfterSuperInit // 0x1cded4c70
    }
}
func wave10_controllerInitPart2_0x1cded4c74() {
    swift_unknownObjectWeakAssign(carriedX0, carriedX1) // 0x1cded4c74
    call_1cdf5b094(selfObject) // 0x1cded4c80
    let ownerFromRange1 = carriedX22 // 0x1cded4c94
    let objFromCall = methodPtrX25(carriedX22, carriedX26) // 0x1cded4cac
    let ownerField = objFromCall.field0xb8 // 0x1cded4cbc
    let weakSelfBox = swift_allocObject(boxMetadata0xba0, 0x18, 7) // 0x1cded4cdc
    swift_unknownObjectWeakInit(weakSelfBox.field0x10, selfObject) // 0x1cded4cf4
    let closureCtx1 = swift_allocObject(ctxMetadata0xee8, 0x30, 7) // 0x1cded4d08
    closureCtx1.field0x10 = ownerFromRange1 // 0x1cded4d10
    closureCtx1.field0x18 = carriedX26 // 0x1cded4d10
    closureCtx1.field0x20 = weakSelfBox // 0x1cded4d18
    closureCtx1.field0x28 = carriedX24 // 0x1cded4d18
    let publisherMetadata = call_1cdeb0b54(metadataDesc0xe0, metadataDesc0xb80) // 0x1cded4d48
    let gotPointer0x188 = loadSigned(0x1e00e4000 + 0x188) // 0x1cded4d5c
    let publisherWitness = call_1cdebcc50(descriptor0xf0, publisherMetadata, conformance0xb80, gotPointer0x188) // 0x1cded4d78
    let closureFn1 = functionPointer(0x1ce1c2000 + 0xb78) // 0x1cded4d88
    let cancellable1 = Publisher.sink(receiveValue: closureFn1, context: closureCtx1, selfType: publisherMetadata, witness: publisherWitness, indirectSelf: ownerField) // 0x1cded4da0
    let cancellablesFieldAddress = selfObject + fieldOffset(0x1e790e000 + 0x7d0) // 0x1cded4db8
    beginAccess(cancellablesFieldAddress, 0x21, 0) // 0x1cded4dd4
    AnyCancellable.store(cancellable1, in: cancellablesFieldAddress) // 0x1cded4ddc
    endAccess(cancellablesFieldAddress) // 0x1cded4de4
    let obj2 = methodPtrX28(ownerFromRange1, carriedX26) // 0x1cded4e0c
    let obj2Field = obj2.field0x78 // 0x1cded4e14
    let keyPath = swift_getKeyPath(pattern0x1ce217000_0xdb0) // 0x1cded4e28
    let registrarAddress = obj2Field + fieldOffset(0x1e7910000 + 0xa08) // 0x1cded4e38
    let accessMetadataSubject = 0x1e7910000 + 0xa00 // 0x1cded4e40
    let accessWitnessSigned = signedPtr(0x1cdeb1000 + 0x300, 0x38ce) // 0x1cded4e48
    let accessMetadata = call_1cdeb0dfc(accessMetadataSubject, accessWitnessSigned, signedPtr(0x1ce1fa000 + 0x960, 0xc6eb)) // 0x1cded4e70
    ObservationRegistrar.access(indirectSubject: obj2Field, keyPath: keyPath, subjectMetadata: accessMetadata) // 0x1cded4e80
    let observedValue = obj2Field.field0x50 // 0x1cded4e88
    let schedulerMetadata = call_1cdead640(0, metadata0x1e7913000_0x790, metadata0x1e016a000_0xce0) // 0x1cded4eac
    let mainQueue = DispatchQueue.main // 0x1cded4eb8
    let schedulerOptionsMetadata = call_1d014d270(0) // 0x1cded4ec8
    let schedulerOptionsValueWitnessSlot = schedulerOptionsMetadata.valueWitness0x38 // 0x1cded4eec
    schedulerOptionsValueWitnessSlot(publisherFromRange1, 1, 1) // 0x1cded4f14
    let typeMetadataA = call_1cdeb0b54(metadataDesc0xc0, conformance0xb28) // 0x1cded4f30
    let receiveOnWitness = call_1cdebcc50(descriptor0xc8, metadataDesc0xc0, conformance0xb28, gotPointer0x188) // 0x1cded4f4c
    let helperResult = call_1cded7d94() // 0x1cded4f54
    let receivedPublisher = Publisher.receive(on: mainQueue, publisher: publisherFromRange1, schedulerMetadata: typeMetadataA, scheduler: schedulerMetadata, options: receiveOnWitness, optionsValue: helperResult) // 0x1cded4f8c
    call_1cdebd834(publisherFromRange1, metadata0x1e7913000_0x7b0, metadata0x1ce1f3000_0x9d0) // 0x1cded4f90
    let weakSelfBox2 = swift_allocObject(boxMetadata0xba0, 0x18, 7) // 0x1cded4fc0
    swift_unknownObjectWeakInit(weakSelfBox2.field0x10, selfObject) // 0x1cded4fd8
    let closureCtx2 = swift_allocObject(ctxMetadata0xf10, 0x28, 7) // 0x1cded4fec
    closureCtx2.field0x10 = ownerFromRange1 // 0x1cded4ff8
    closureCtx2.field0x18 = carriedX26 // 0x1cded4ff8
    closureCtx2.field0x20 = weakSelfBox2 // 0x1cded4ffc
    let closureCtx3 = swift_allocObject(ctxMetadata0xf38, 0x20, 7) // 0x1cded5010
    let closureFn3 = functionPointer(0x1ce1c2000 + 0xb84) // 0x1cded5018
    closureCtx3.field0x10 = closureFn3 // 0x1cded5028
    closureCtx3.field0x18 = closureCtx2 // 0x1cded5028
    let gotPointer0xc8 = loadSigned(0x1e00e4000 + 0xc8) // 0x1cded5040
    let receiveWitness = call_1cdebcc50(descriptor0x1b0, metadata0x1a0, conformance0xda0, gotPointer0xc8) // 0x1cded5058
    let closureFn2 = functionPointer(0x1ce1c2000 + 0xb90) // 0x1cded5070
    let cancellable2 = Publisher.sink(receiveValue: closureFn2, context: closureCtx3, selfType: spilledX22_0x170, witness: receiveWitness, indirectSelf: receivedPublisher) // 0x1cded508c
}

extension NowPlayingViewController {
    func initRangeThree(slot168: AnyObject, slot22: AnyObject, slot20: AnyCancellable, cancellables: inout Set<AnyCancellable>) {
        let observedValue = slot168 // 0x1cded509c
        observedValue.method8(self, slot22) // 0x1cded50b4
        let cancellableSlot = slot20 // 0x1cded50c0
        cancellableSlot.store(in: &cancellables) // 0x1cded50d8
        let notificationCenterType = NSNotificationCenter.self // 0x1cded50f0
        let defaultCenter = NotificationCenter.default // 0x1cded50f8
        let notificationName = globalNotificationNameA // 0x1cded5110
        let namePublisher = defaultCenter.publisher(for: notificationName, object: nil) // 0x1cded5124
        let slot88 = x25 // 0x1cded5134
        let mainQueue = DispatchQueue.main // 0x1cded5138
        let receiverSlot = slot_e0 // 0x1cded5144
        unnamedWitness(receiverSlot, 1, 1, slot8, slot10, slot28) // 0x1cded5174
        let scheduledPublisher = unnamedCall_1cdebd834(receiverSlot) // 0x1cded51fc
        let slot70 = slot_stored_at_0x200 // 0x1cded5200
        slot70.method8(slot22, x25) // 0x1cded5224
        let inlineClosureContext = allocateClosureContext(size: 0x18) // 0x1cded523c
        let weakBoxA = inlineClosureContext // 0x1cded5244
        weakBoxA.weakInit(x24) // 0x1cded5248
        let closureContextB = allocateClosureContext(size: 0x28) // 0x1cded5260
        closureContextB.capture(x23, x26) // 0x1cded5270
        closureContextB.capture(weakBoxA) // 0x1cded5274
        let sinkClosureA = closureFunctionA_0x1ce1c2000 // 0x1cded5284
        let sinkResultA = unnamedCall_1cdebcc50(sinkClosureA, closureContextB, x19) // 0x1cded5294
        let sinkCancellableA = sinkResultA // 0x1cded529c
        let sinkSubscriberA = sinkCancellableA.sink(receiveValue: closureFunctionB_0x1ce1c2000) // 0x1cded52cc
        let observationA = sinkSubscriberA // 0x1cded52d0
        let slot80Method = slot_stored_at_0x2e8 // 0x1cded52dc
        slot80Method.method8(slot28, x24) // 0x1cded52fc
        let slot19Cancellable = slot19 // 0x1cded5308
        slot19Cancellable.store(in: &cancellables) // 0x1cded5320
        let secondDefaultCenter = NotificationCenter.default // 0x1cded5338
        let namePublisherB = secondDefaultCenter.publisher(for: globalNotificationNameB, object: nil) // 0x1cded5358
        let slot88Second = slot88 // 0x1cded5368
        let mainQueueSecond = DispatchQueue.main // 0x1cded5370
        let receiverSlotSecond = slot_e0 // 0x1cded537c
        unnamedWitness(receiverSlotSecond, 1, 1, slot8, slot10, slot28) // 0x1cded53ac
        let scheduledPublisherSecond = unnamedCall_1cdebd834(receiverSlotSecond) // 0x1cded53f4
        let slot70Second = slot70 // 0x1cded53f8
        slot70Second.method8(slot22, x23) // 0x1cded5414
        let inlineClosureContextB = allocateClosureContext(size: 0x18) // 0x1cded542c
        let weakBoxB = inlineClosureContextB // 0x1cded5430
        weakBoxB.weakInit(slot58) // 0x1cded5444
        let closureContextC = allocateClosureContext(size: 0x28) // 0x1cded5460
        closureContextC.capture(slot_e8, x27) // 0x1cded546c
        closureContextC.capture(weakBoxB) // 0x1cded5470
        let sinkClosureB = closureFunctionC_0x1ce1c2000 // 0x1cded5484
        let sinkResultB = unnamedCall_1cdebcc50(sinkClosureB, closureContextC, slot78) // 0x1cded5498
        let sinkCancellableB = sinkResultB // 0x1cded54a0
        let slot80Second = slot_stored_at_0x2e8 // 0x1cded54b8
// UNREAD 0x1cded54bc
}
}
func wave10_nowPlayingPresentationState_0x1ce1ba3cc() {
    func nowPlayingPresentationState<Controller>(_ viewController: NowPlayingViewController<Controller>) -> NowPlayingPresentationSnapshot { // 0x1ce1ba3cc
        let controllerSelf = viewController // 0x1ce1ba3f0
        var resultSnapshot = NowPlayingPresentationSnapshot() // 0x1ce1ba3f4
        let controllerClassObject = viewController.isa // 0x1ce1ba3f8
        let unusedControllerIvar = viewController.ivarAtGlobalOffset0xa90 // 0x1ce1ba410
        let genericMetadata = controllerClassObject.metadataAt0x58 // 0x1ce1ba424
        let witnessFunctionPointer = genericMetadata.functionAt0x50 // 0x1ce1ba42c
        let genericWitnessTable = controllerClassObject.metadataAt0x50 // 0x1ce1ba440
        let calleeSelf = genericWitnessTable // 0x1ce1ba448
        let calleeMetadata = genericMetadata // 0x1ce1ba44c
        let spilledWitnessFunctionPointer = witnessFunctionPointer // 0x1ce1ba450
        // UNREAD 0x1ce1ba45c
        let controllerModel = unreadCallResult // 0x1ce1ba460
        let observedModel = controllerModel.field0xa8 // 0x1ce1ba464
        let keyPathPattern = keyPathPatternAt0x1ce217c20 // 0x1ce1ba468
        let keyPathForAccess = swiftGetKeyPath(keyPathPattern) // 0x1ce1ba470
        let registrarOffset = ivarOffsetFromGlobal0x7b0 // 0x1ce1ba478
        let registrarFieldAddress = observedModel + registrarOffset // 0x1ce1ba480
        var observedModelForAccess = observedModel // 0x1ce1ba484
        let accessMetadataArgument = typeMetadataGlobal0x1e7911000_0x7a8 // 0x1ce1ba488
        let accessFunctionArgument = accessorFunction0x1cdeb0e54 // 0x1ce1ba490
        let accessContextArgument = accessorContext0x1ce1f97a8 // 0x1ce1ba4a4
        // UNREAD 0x1ce1ba4b8
        let keyPathValueWitness = unreadAccessorResult // 0x1ce1ba4bc
        ObservationRegistrar.access(&observedModelForAccess, keyPath: keyPathForAccess, witness: keyPathValueWitness) // 0x1ce1ba4c8
        let presentationStateOffset = ivarOffsetFromGlobal0x260 // 0x1ce1ba4d0
        let presentationStatePointer = observedModel + presentationStateOffset // 0x1ce1ba4d8
        let presentationStateHead = presentationStatePointer.bytes0to15 // 0x1ce1ba4dc
        let presentationStateTagWord = presentationStatePointer.bytes16to23 // 0x1ce1ba4e4
        let presentationStateMiddle = presentationStatePointer.bytes24to39 // 0x1ce1ba4e8
        let presentationStateTail = presentationStatePointer.bytes40to55 // 0x1ce1ba4f0
        let presentationStateFlag = presentationStatePointer.byte56 // 0x1ce1ba4f8
        if (presentationStateTagWord & 0xff00) == 0x500 { // 0x1ce1ba504
            let hostViewControllerSelf = controllerSelf // 0x1ce1ba510
            // UNREAD 0x1ce1ba514
            let hostCandidate = unreadHelperResult // 0x1ce1ba518
            let hostCandidateWindow = hostCandidate.window // 0x1ce1ba51c
            let hostForPresentation: UIView // 0x1ce1ba530
            if hostCandidateWindow == nil { // 0x1ce1ba530
                let selfView = controllerSelf.view // 0x1ce1ba574
                if selfView == nil { breakpointTrap1() } // 0x1ce1ba584
                let selfViewWindow = selfView.window // 0x1ce1ba58c
                if selfViewWindow == nil { // 0x1ce1ba5a0
                    let selfViewAgain = controllerSelf.view // 0x1ce1ba604
                    if selfViewAgain == nil { breakpointTrap1() } // 0x1ce1ba614
                    hostForPresentation = selfViewAgain // 0x1ce1ba548
                } else {
                    hostForPresentation = selfViewWindow // 0x1ce1ba5a0
                }
            } else {
                hostForPresentation = controllerSelf.ivarAtGlobalOffset0xb90 // 0x1ce1ba538
            }
            // UNREAD 0x1ce1ba5b8
            let presentationModel = unreadWitnessResult // 0x1ce1ba5bc
            let presentationModelField = presentationModel.field0xa8 // 0x1ce1ba5c0
            // UNREAD 0x1ce1ba5d8
            return resultSnapshot // 0x1ce1ba5e4
        } else {
            resultSnapshot.bytes0to15 = presentationStateHead // 0x1ce1ba550
            resultSnapshot.bytes16to23 = presentationStateTagWord // 0x1ce1ba558
            resultSnapshot.bytes24to39 = presentationStateMiddle // 0x1ce1ba55c
            resultSnapshot.bytes40to55 = presentationStateTail // 0x1ce1ba564
            resultSnapshot.byte56 = presentationStateFlag // 0x1ce1ba568
            return resultSnapshot // 0x1ce1ba570
        }
    } // 0x1ce1ba5e4
}
func wave10_collapseDarkGlassStyle_0x1ce1b9bec() {
    callAuthenticated(target: x16, modifier: x17) // 0x1ce1b9bec
    x9 = sp // 0x1ce1b9bf0
    x8 = x8 + 0xf // 0x1ce1b9bf4
    x8 = x8 & 0xfffffffffffffff0 // 0x1ce1b9bf8
    x25 = x9 - x8 // 0x1ce1b9bfc
    sp = x25 // 0x1ce1b9c00
    x8 = 0x1e790e000 // 0x1ce1b9c04
    x8 = load(x8 + 0xa90) // 0x1ce1b9c08
    x20 = load(x20 + x8) // 0x1ce1b9c0c
    x16 = x26 & x21 // 0x1ce1b9c10
    x17 = x22 // 0x1ce1b9c14
    x17 = movk(x17, 0x6ae1, lsl: 48) // 0x1ce1b9c18
    x16 = authenticateDataAddress(x16, modifier: x17) // 0x1ce1b9c1c
    x1 = load(x16 + 0x58) // 0x1ce1b9c20
    x8 = x1 // 0x1ce1b9c24
    x8 = x8 + 0x28; x9 = load(x8) // 0x1ce1b9c28
    x16 = x26 & x21 // 0x1ce1b9c2c
    x17 = x22 // 0x1ce1b9c30
    x17 = movk(x17, 0x6ae1, lsl: 48) // 0x1ce1b9c34
    x16 = authenticateDataAddress(x16, modifier: x17) // 0x1ce1b9c38
    x0 = load(x16 + 0x50) // 0x1ce1b9c3c
    x17 = x8 // 0x1ce1b9c40
    x17 = movk(x17, 0x3906, lsl: 48) // 0x1ce1b9c44
    callAuthenticated(target: x9, modifier: x17) // 0x1ce1b9c48
    x20 = x0 // 0x1ce1b9c4c
    x21 = load(x0 + 0x28) // 0x1ce1b9c50
    x0 = 0x1ce217000 // 0x1ce1b9c5c
    x0 = x0 + 0xc80 // 0x1ce1b9c60
    x0 = swiftGetKeyPath(x0) // 0x1ce1b9c64
    x26 = x0 // 0x1ce1b9c68
    x8 = 0x1e790f000 // 0x1ce1b9c6c
    x8 = load(x8 + 0x778) // 0x1ce1b9c70
    x20 = x21 + x8 // 0x1ce1b9c74
    store(x21, to: x29 - 0x58) // 0x1ce1b9c78
    x0 = 0x1e790f000 // 0x1ce1b9c7c
    x0 = x0 + 0x770 // 0x1ce1b9c80
    x16 = 0x1cdee9000 // 0x1ce1b9c84
    x16 = x16 + 0xf48 // 0x1ce1b9c88
    x17 = 0x38ce // 0x1ce1b9c8c
    x16 = pacia(x16, x17) // 0x1ce1b9c90
    x1 = x16 // 0x1ce1b9c94
    x16 = 0x1ce216000 // 0x1ce1b9c98
    x16 = x16 + 0x218 // 0x1ce1b9c9c
    x17 = 0xc6eb // 0x1ce1b9ca0
    x16 = pacda(x16, x17) // 0x1ce1b9ca4
    x2 = x16 // 0x1ce1b9ca8
    x0 = call(0x1cdeb0dfc) // 0x1ce1b9cac
    x2 = x0 // 0x1ce1b9cb0
    x0 = x29 - 0x58 // 0x1ce1b9cb4
    x1 = x26 // 0x1ce1b9cb8
    observationRegistrarAccess(registrar: x0, keyPath: x1, owner: x2) // 0x1ce1b9cbc
    w28 = loadByte(x21 + 0x10) // 0x1ce1b9cc4
    x21 = 0x1e790e000 // 0x1ce1b9ccc
    x8 = load(x21 + 0x898) // 0x1ce1b9cd0
    x0 = load(x22 + x8) // 0x1ce1b9cd4
    if x0 == 0 { breakpointTrap() } // 0x1ce1b9cd8
    x0 = msgSend(x0, traitCollection) // 0x1ce1b9cdc
    x20 = x0 // 0x1ce1b9ce8
    x0 = msgSend(x0, accessibilityContrast) // 0x1ce1b9cec
    x26 = x0 // 0x1ce1b9cf0
    flags = compare(w28, 2) // 0x1ce1b9cf8
    flags = conditionalCompare(x26, 1, nzcv: 4, if: .equal, flags) // 0x1ce1b9cfc
    w8 = set(if: .notEqual, flags) // 0x1ce1b9d00
    store(w8, to: x29 - 0x5c) // 0x1ce1b9d04
    x8 = 0x1e790d000 // 0x1ce1b9d08
    x8 = load(x8 + 0x268) // 0x1ce1b9d0c
    flags = compareNegative(x8, 1) // 0x1ce1b9d10
    if flags.notEqual { branch(to: 0x1ce1b9ee0) } // 0x1ce1b9d14
    x1 = 0x1e7926000 // 0x1ce1b9d18
    x1 = x1 + 0x7a0 // 0x1ce1b9d1c
    x0 = x23 // 0x1ce1b9d20
    x0 = call(0x1cdeb13fc) // 0x1ce1b9d24
    x1 = x0 // 0x1ce1b9d28
    x8 = x24 // 0x1ce1b9d2c
    x8 = x8 + 0x10; x9 = load(x8) // 0x1ce1b9d30
    x0 = x25 // 0x1ce1b9d34
    x2 = x23 // 0x1ce1b9d38
    x17 = x8 // 0x1ce1b9d3c
    x17 = movk(x17, 0xe3ba, lsl: 48) // 0x1ce1b9d40
    callAuthenticated(target: x9, modifier: x17) // 0x1ce1b9d44
    x20 = x25 // 0x1ce1b9d48
    x0 = loggerLogObject(self: x20) // 0x1ce1b9d4c
    x20 = x0 // 0x1ce1b9d50
    x0 = defaultOSLogType() // 0x1ce1b9d54
    x27 = x0 // 0x1ce1b9d58
    w1 = w0 & 0xff // 0x1ce1b9d5c
    x0 = x20 // 0x1ce1b9d60
    w0 = osLogTypeEnabled(x0, w1) // 0x1ce1b9d64
    if w0 == 0 { branch(to: 0x1ce1b9e18) } // 0x1ce1b9d68
    flags = compare(x26, 1) // 0x1ce1b9d6c
    x21 = x19 // 0x1ce1b9d70
    w19 = set(if: .equal, flags) // 0x1ce1b9d74
    flags = compare(w28, 2) // 0x1ce1b9d78
    w28 = set(if: .equal, flags) // 0x1ce1b9d7c
    w0 = 0x14 // 0x1ce1b9d80
    x1 = -1 // 0x1ce1b9d84
    x0 = swiftSlowAlloc(x0, x1) // 0x1ce1b9d88
    x26 = x0 // 0x1ce1b9d8c
    x8 = 0x1ce217000 // 0x1ce1b9d90
    d0 = load(x8 + 0x778) // 0x1ce1b9d94
    storeFloat(s0, to: x0) // 0x1ce1b9d98
    store(x23, to: x29 - 0x70) // 0x1ce1b9d9c
    w23 = load(x29 - 0x5c) // 0x1ce1b9da0
    storeWord(w23, to: x0 + 0x4) // 0x1ce1b9da4
    w8 = 0x400 // 0x1ce1b9da8
    storeHalf(w8, to: x0 + 0x8) // 0x1ce1b9dac
    storeWord(w28, to: x0 + 0xa) // 0x1ce1b9db0
    storeHalf(w8, to: x0 + 0xe) // 0x1ce1b9db4
    storeWord(w19, to: x0 + 0x10) // 0x1ce1b9db8
    x19 = x21 // 0x1ce1b9dbc
    x21 = 0x1e790e000 // 0x1ce1b9dc0
    x0 = 0x1cdeaa000 // 0x1ce1b9dc4
    x0 = x0 + 0x0 // 0x1ce1b9dc8
    x3 = 0x1ce278000 // 0x1ce1b9dcc
    x3 = x3 + 0x740 // 0x1ce1b9dd0
    w2 = w27 & 0xff // 0x1ce1b9dd4
    x1 = x20 // 0x1ce1b9dd8
    x4 = x26 // 0x1ce1b9ddc
    w5 = 0x14 // 0x1ce1b9de0
    osLogImpl(x0, x1, w2, x3, x4, w5) // 0x1ce1b9de4
    x0 = x26 // 0x1ce1b9de8
    x1 = -1 // 0x1ce1b9dec
    x2 = -1 // 0x1ce1b9df0
    swiftSlowDealloc(x0, x1, x2) // 0x1ce1b9df4
    x24 = x24 + 0x8; x8 = load(x24) // 0x1ce1b9dfc
    x0 = x25 // 0x1ce1b9e00
    x1 = load(x29 - 0x70) // 0x1ce1b9e04
    x17 = x24 // 0x1ce1b9e08
    x17 = movk(x17, 0x4f8, lsl: 48) // 0x1ce1b9e0c
    callAuthenticated(target: x8, modifier: x17) // 0x1ce1b9e10
    branch(to: 0x1ce1b9e38) // 0x1ce1b9e14
    x24 = x24 + 0x8; x8 = load(x24) // 0x1ce1b9e18
    x0 = x25 // 0x1ce1b9e1c
    x1 = x23 // 0x1ce1b9e20
    x17 = x24 // 0x1ce1b9e24
    x17 = movk(x17, 0x4f8, lsl: 48) // 0x1ce1b9e28
    callAuthenticated(target: x8, modifier: x17) // 0x1ce1b9e2c
    w23 = load(x29 - 0x5c) // 0x1ce1b9e34
    x8 = load(x21 + 0x898) // 0x1ce1b9e38
    x20 = load(x22 + x8) // 0x1ce1b9e3c
    if w23 == 0 { branch(to: 0x1ce1b9e78) } // 0x1ce1b9e40
    if x20 == 0 { breakpointTrap() } // 0x1ce1b9e44
    x22 = x20 // 0x1ce1b9e4c
    x8 = x19 // 0x1ce1b9e50
    x20 = x22 // 0x1ce1b9e54
    x0 = traitOverridesGetter(self: x20) // 0x1ce1b9e58
    x2 = 0x1e015e000 // 0x1ce1b9e5c
    x2 = load(x2 + 0x48) // 0x1ce1b9e60
    w0 = 2 // 0x1ce1b9e64
    x1 = load(x29 - 0x68) // 0x1ce1b9e68
    x20 = x19 // 0x1ce1b9e6c
    userInterfaceStyleSetter(x0, x1, x2, self: x20) // 0x1ce1b9e70
    branch(to: 0x1ce1b9eb0) // 0x1ce1b9e74
    if x20 == 0 { breakpointTrap() } // 0x1ce1b9e78
    x0 = 0 // 0x1ce1b9e7c
    x22 = x20 // 0x1ce1b9e8c
    x8 = x19 // 0x1ce1b9e90
    x20 = x22 // 0x1ce1b9e94
    x0 = traitOverridesGetter(self: x20) // 0x1ce1b9e98
    x1 = 0x1e015e000 // 0x1ce1b9e9c
    x1 = load(x1 + 0x198) // 0x1ce1b9ea0
    x0 = x21 // 0x1ce1b9ea4
    x20 = x19 // 0x1ce1b9ea8
    userInterfaceStyleOverrideRemove(x0, x1, self: x20) // 0x1ce1b9eac
    x0 = x19 // 0x1ce1b9eb0
    x20 = x22 // 0x1ce1b9eb4
    traitOverridesSetter(x0, self: x20) // 0x1ce1b9eb8
    sp = x29 - 0x50 // 0x1ce1b9ec0
    x29 = load(sp + 0x50); x30 = load(sp + 0x58) // 0x1ce1b9ec4
    x20 = load(sp + 0x40); x19 = load(sp + 0x48) // 0x1ce1b9ec8
    x22 = load(sp + 0x30); x21 = load(sp + 0x38) // 0x1ce1b9ecc
    x24 = load(sp + 0x20); x23 = load(sp + 0x28) // 0x1ce1b9ed0
    x26 = load(sp + 0x10); x25 = load(sp + 0x18) // 0x1ce1b9ed4
    x28 = load(sp); x27 = load(sp + 0x8); sp = sp + 0x60 // 0x1ce1b9ed8
    return // 0x1ce1b9edc
    x0 = 0x1e790d000 // 0x1ce1b9ee0
    x0 = x0 + 0x268 // 0x1ce1b9ee4
    x16 = 0x1cdee4000 // 0x1ce1b9ee8
    x16 = x16 + 0x458 // 0x1ce1b9eec
    x16 = paciza(x16) // 0x1ce1b9ef0
    x1 = x16 // 0x1ce1b9ef4
    swiftOnce(x0, x1) // 0x1ce1b9ef8
    branch(to: 0x1ce1b9d18) // 0x1ce1b9efc
}
#endif
#if MCUI_UNREAD
func wave10_controllerInitPart4_0x1cded54bc() {
    func nowPlayingInitTailRange4() -> UInt64 { // 0x1cded54bc
    var x0, x1, x2, x3, x8, x9, x10, x16, x17, x19, x20, x21, x22, x23, x24, x25, x26, x27, x28: UInt64 // 0x1cded54bc
    var q0: SIMD16<UInt8> // 0x1cded54bc
    x17 = x9 // 0x1cded54bc
    x17 = (x17 & 0xffff_ffff_ffff) | (UInt64(0x4f8) << 48) // 0x1cded54c0
    callAuthenticated(x8, discriminator: x17) // 0x1cded54c4
    x1 = stackAddress(-0x90) // 0x1cded54c8
    x0 = x19 // 0x1cded54cc
    x2 = 0x21 // 0x1cded54d0
    x3 = 0 // 0x1cded54d4
    swift_beginAccess(x0, x1, x2, x3) // 0x1cded54d8
    x0 = x19 // 0x1cded54dc
    x0 = AnyCancellable_store(in: x0, x1) // 0x1cded54e0
    x0 = stackAddress(-0x90) // 0x1cded54e4
    swift_endAccess(x0) // 0x1cded54e8
    swift_release(x20) // 0x1cded54ec
    x0 = pageBase(0x1e7913000) // 0x1cded54f0
    x0 = x0 + 0x3f0 // 0x1cded54f4
    x1 = pageBase(0x1ce210000) // 0x1cded54f8
    x1 = x1 + 0xbc0 // 0x1cded54fc
    x0 = metadataAccessor_0x1cdeb0b54(x0, x1) // 0x1cded5500
    x19 = x0 // 0x1cded5504
    x1 = 0x30 // 0x1cded5508
    x2 = 7 // 0x1cded550c
    x0 = swift_allocObject(x0, x1, x2) // 0x1cded5510
    x22 = x0 // 0x1cded5514
    x8 = pageBase(0x1ce1e8000) // 0x1cded5518
    q0 = load128(x8 + 0xed0) // 0x1cded551c
    storeQ(stackAddress(-0xd0), q0) // 0x1cded5520
    storeQ(x0 + 0x10, q0) // 0x1cded5524
    x0 = 0 // 0x1cded5528
    x0 = UITraitUserInterfaceStyle_metadata(x0) // 0x1cded552c
    x8 = pageBase(0x1e015e000) // 0x1cded5530
    x8 = load64(x8 + 0x198) // 0x1cded5534
    storePair(x22 + 0x20, x0, x8) // 0x1cded5538
    x0 = pageBase(0x1ee6b9000) // 0x1cded553c
    x0 = x0 + 0xfb0 // 0x1cded5540
    x1 = 0x20 // 0x1cded5544
    x2 = 7 // 0x1cded5548
    x0 = swift_allocObject(x0, x1, x2) // 0x1cded554c
    x24 = x0 // 0x1cded5550
    x8 = stackAddress(-0x60) // 0x1cded5554
    x25 = load64(x8 - 0x100) // 0x1cded5558
    x8 = stackAddress(-0x40) // 0x1cded555c
    x23 = load64(x8 - 0x100) // 0x1cded5560
    storePair(x0 + 0x10, x25, x23) // 0x1cded5564
    x0 = objcRetainX26(x0) // 0x1cded5568
    x20 = x0 // 0x1cded556c
    x0 = x25 // 0x1cded5570
    swift_unknownObjectRetain(x0) // 0x1cded5574
    x0 = objcRetainX20(x0) // 0x1cded5578
    x21 = x0 // 0x1cded557c
    x16 = pageBase(0x1ce1c2000) // 0x1cded5580
    x16 = x16 + 0xc0c // 0x1cded5584
    x17 = 0xebca // 0x1cded5588
    x16 = pointerAuthSign(x16, x17) // 0x1cded558c
    x1 = x16 // 0x1cded5590
    x0 = x22 // 0x1cded5594
    x2 = x24 // 0x1cded5598
    x3 = x23 // 0x1cded559c
    x20 = x21 // 0x1cded55a0
    x0 = UIViewController_registerForTraitChanges(x0, handler: x1, context: x2, extra: x3, selfValue: x20) // 0x1cded55a4
    x20 = x0 // 0x1cded55a8
    swift_release(x22) // 0x1cded55ac
    swift_release(x24) // 0x1cded55b0
    x0 = x20 // 0x1cded55b4
    swift_unknownObjectRelease(x0) // 0x1cded55b8
    x0 = x19 // 0x1cded55bc
    x1 = 0x30 // 0x1cded55c0
    x2 = 7 // 0x1cded55c4
    x0 = swift_allocObject(x0, x1, x2) // 0x1cded55c8
    x22 = x0 // 0x1cded55cc
    q0 = loadQ(stackAddress(-0xd0)) // 0x1cded55d0
    storeQ(x0 + 0x10, q0) // 0x1cded55d4
    x0 = 0 // 0x1cded55d8
    x0 = UITraitAccessibilityContrast_metadata(x0) // 0x1cded55dc
    x8 = pageBase(0x1e015e000) // 0x1cded55e0
    x8 = load64(x8 + 0x220) // 0x1cded55e4
    storePair(x22 + 0x20, x0, x8) // 0x1cded55e8
    x0 = pageBase(0x1ee6b9000) // 0x1cded55ec
    x0 = x0 + 0xfd8 // 0x1cded55f0
    x1 = 0x18 // 0x1cded55f4
    x2 = 7 // 0x1cded55f8
    x0 = swift_allocObject(x0, x1, x2) // 0x1cded55fc
    x24 = x0 // 0x1cded5600
    store64(x0 + 0x10, x23) // 0x1cded5604
    x16 = pageBase(0x1ce1c2000) // 0x1cded5608
    x16 = x16 + 0xc24 // 0x1cded560c
    x17 = 0xebca // 0x1cded5610
    x16 = pointerAuthSign(x16, x17) // 0x1cded5614
    x1 = x16 // 0x1cded5618
    x0 = x22 // 0x1cded561c
    x2 = x24 // 0x1cded5620
    x3 = x23 // 0x1cded5624
    x20 = x21 // 0x1cded5628
    x0 = UIViewController_registerForTraitChanges(x0, handler: x1, context: x2, extra: x3, selfValue: x20) // 0x1cded562c
    x20 = x0 // 0x1cded5630
    swift_release(x22) // 0x1cded5634
    swift_release(x24) // 0x1cded5638
    x0 = x20 // 0x1cded563c
    swift_unknownObjectRelease(x0) // 0x1cded5640
    x20 = x25 // 0x1cded5644
    x26 = load64(stackAddress(-0xe8)) // 0x1cded5648
    x0 = x26 // 0x1cded564c
    x1 = x27 // 0x1cded5650
    (x8, x28) = loadPair(stackAddress(-0x100)) // 0x1cded5654
    x17 = x28 // 0x1cded5658
    x17 = (x17 & 0xffff_ffff_ffff) | (UInt64(0x3906) << 48) // 0x1cded565c
    x0 = callAuthenticated(x8, discriminator: x17) // 0x1cded5660
    x22 = x0 // 0x1cded5664
    x20 = load64(x0 + 0x48) // 0x1cded5668
    swift_retain(x20) // 0x1cded566c
    swift_release(x22) // 0x1cded5670
    x0 = x21 // 0x1cded5674
    x0 = msgSend_traitCollection(x0) // 0x1cded5678
    nopMarker() // 0x1cded567c
    x0 = objcRetainAutoreleasedReturnValue(x0) // 0x1cded5680
    x22 = x0 // 0x1cded5684
    objc_release(x21) // 0x1cded5688
    x0 = x22 // 0x1cded568c
    x0 = msgSend_accessibilityContrast(x0) // 0x1cded5690
    x24 = x0 // 0x1cded5694
    objc_release(x22) // 0x1cded5698
    x0 = x24 // 0x1cded569c
    x24 = x25 // 0x1cded56a0
    helper_0x1cded617c(x0) // 0x1cded56a4
    swift_release(x20) // 0x1cded56a8
    x0 = x19 // 0x1cded56ac
    x1 = 0x30 // 0x1cded56b0
    x2 = 7 // 0x1cded56b4
    x0 = swift_allocObject(x0, x1, x2) // 0x1cded56b8
    x19 = x0 // 0x1cded56bc
    q0 = loadQ(stackAddress(-0xd0)) // 0x1cded56c0
    storeQ(x0 + 0x10, q0) // 0x1cded56c4
    x0 = 0 // 0x1cded56c8
    x0 = UITraitPreferredContentSizeCategory_metadata(x0) // 0x1cded56cc
    x8 = pageBase(0x1e015e000) // 0x1cded56d0
    x8 = load64(x8 + 0x3e8) // 0x1cded56d4
    storePair(x19 + 0x20, x0, x8) // 0x1cded56d8
    x0 = pageBase(0x1ee6ba000) // 0x1cded56dc
    x0 = x0 + 0x0 // 0x1cded56e0
    x1 = 0x18 // 0x1cded56e4
    x2 = 7 // 0x1cded56e8
    x0 = swift_allocObject(x0, x1, x2) // 0x1cded56ec
    x22 = x0 // 0x1cded56f0
    store64(x0 + 0x10, x23) // 0x1cded56f4
    x16 = pageBase(0x1ce1c2000) // 0x1cded56f8
    x16 = x16 + 0xc28 // 0x1cded56fc
    x17 = 0xebca // 0x1cded5700
    x16 = pointerAuthSign(x16, x17) // 0x1cded5704
    x1 = x16 // 0x1cded5708
    x0 = x19 // 0x1cded570c
    x2 = x22 // 0x1cded5710
    x3 = x23 // 0x1cded5714
    x20 = x21 // 0x1cded5718
    x0 = UIViewController_registerForTraitChanges(x0, handler: x1, context: x2, extra: x3, selfValue: x20) // 0x1cded571c
    x20 = x0 // 0x1cded5720
    swift_release(x19) // 0x1cded5724
    swift_release(x22) // 0x1cded5728
    x0 = x20 // 0x1cded572c
    swift_unknownObjectRelease(x0) // 0x1cded5730
    x20 = x25 // 0x1cded5734
    x23 = x26 // 0x1cded5738
    x0 = x26 // 0x1cded573c
    x1 = x27 // 0x1cded5740
    x25 = x27 // 0x1cded5744
    x27 = x28 // 0x1cded5748
    x9 = load64(stackAddress(-0x100)) // 0x1cded574c
    x26 = x9 // 0x1cded5750
    x17 = x28 // 0x1cded5754
    x17 = (x17 & 0xffff_ffff_ffff) | (UInt64(0x3906) << 48) // 0x1cded5758
    x0 = callAuthenticated(x9, discriminator: x17) // 0x1cded575c
    x19 = x0 // 0x1cded5760
    x20 = load64(x0 + 0x48) // 0x1cded5764
    swift_retain(x20) // 0x1cded5768
    swift_release(x19) // 0x1cded576c
    x0 = x21 // 0x1cded5770
    x0 = msgSend_traitCollection(x0) // 0x1cded5774
    nopMarker() // 0x1cded5778
    x0 = objcRetainAutoreleasedReturnValue(x0) // 0x1cded577c
    x19 = x0 // 0x1cded5780
    objc_release(x21) // 0x1cded5784
    x0 = x19 // 0x1cded5788
    x0 = msgSend_preferredContentSizeCategory(x0) // 0x1cded578c
    nopMarker() // 0x1cded5790
    x0 = objcRetainAutoreleasedReturnValue(x0) // 0x1cded5794
    x22 = x0 // 0x1cded5798
    objc_release(x19) // 0x1cded579c
    x0 = x22 // 0x1cded57a0
    x0 = UIContentSizeCategory_isAccessibilityCategory_getter(x0) // 0x1cded57a4
    x19 = x0 // 0x1cded57a8
    objc_release(x22) // 0x1cded57ac
    x22 = x23 // 0x1cded57b0
    w0 = x19 & 1 // 0x1cded57b4
    helper_0x1cdeec1e4(x0) // 0x1cded57b8
    swift_release(x20) // 0x1cded57bc
    x1 = x25 // 0x1cded57c0
    x9 = x25 // 0x1cded57c4
    x9 = x9 + 0x38 // 0x1cded57c8
    x10 = load64(x9) // 0x1cded57c8
    x8 = stackAddress(-0x90) // 0x1cded57cc
    x20 = x24 // 0x1cded57d0
    x0 = x23 // 0x1cded57d4
    x17 = x9 // 0x1cded57d8
    x17 = (x17 & 0xffff_ffff_ffff) | (UInt64(0x4b7) << 48) // 0x1cded57dc
    callAuthenticated(x10, discriminator: x17) // 0x1cded57e0
    x23 = load64(stackAddress(-0x90)) // 0x1cded57e4
    x19 = load64(stackAddress(-0x88)) // 0x1cded57e4
    x8 = load64(stackAddress(-0x78)) // 0x1cded57e8
    swift_release(x8) // 0x1cded57ec
    if x19 != 0 { // 0x1cded57f0
    x27 = (x27 & 0xffff_ffff_ffff) | (UInt64(0x3906) << 48) // 0x1cded57f4
    x20 = x24 // 0x1cded57f8
    x0 = x22 // 0x1cded57fc
    x1 = x25 // 0x1cded5800
    x22 = callAuthenticated(x26, discriminator: x27, x0, x1) // 0x1cded5804
    x22 = x0 // 0x1cded5808
    x20 = load64(x0 + 0x78) // 0x1cded580c
    swift_retain(x20) // 0x1cded5810
    swift_release(x22) // 0x1cded5814
    storePair(stackAddress(-0x90), x23, x19) // 0x1cded5818
    x0 = stackAddress(-0x90) // 0x1cded581c
    helper_0x1cdff9710(x0) // 0x1cded5820
    x0 = x19 // 0x1cded5824
    swift_bridgeObjectRelease(x0) // 0x1cded5828
    swift_release(x20) // 0x1cded582c
    } // 0x1cded582c
    x0 = pageBase(0x1e7913000) // 0x1cded5830
    x0 = x0 + 0x3e0 // 0x1cded5834
    x1 = pageBase(0x1ce1ed000) // 0x1cded5838
    x1 = x1 + 0x360 // 0x1cded583c
    x0 = metadataAccessor_0x1cdeb0b54(x0, x1) // 0x1cded5840
    x1 = stackAddress(-0xc0) // 0x1cded5844
    x0 = swift_initStackObject(x0, x1) // 0x1cded5848
    x19 = x0 // 0x1cded584c
    x8 = pageBase(0x1ce1ed000) // 0x1cded5850
    q0 = load128(x8 + 0x250) // 0x1cded5854
    storeQ(x0 + 0x10, q0) // 0x1cded5858
    x0 = pageBase(0x1ce217000) // 0x1cded585c
    x0 = x0 + 0xdd8 // 0x1cded5860
    x0 = swift_getKeyPath(x0) // 0x1cded5864
    x20 = x19 // 0x1cded5868
    x20 = x20 + 0x20 // 0x1cded586c
    store64(x20, x0) // 0x1cded586c
    x0 = pageBase(0x1ce217000) // 0x1cded5870
    x0 = x0 + 0xe00 // 0x1cded5874
    x0 = swift_getKeyPath(x0) // 0x1cded5878
    store64(x19 + 0x28, x0) // 0x1cded587c
    x0 = x19 // 0x1cded5880
    helper_0x1cdeea448(x0) // 0x1cded5884
    x0 = x24 // 0x1cded5888
    swift_unknownObjectRelease(x0) // 0x1cded588c
    x0 = x19 // 0x1cded5890
    swift_setDeallocating(x0) // 0x1cded5894
    x1 = load64(x19 + 0x10) // 0x1cded5898
    x8 = pageBase(0x1e0169000) // 0x1cded589c
    x8 = load64(x8 + 0x420) // 0x1cded58a0
    x2 = x8 + 8 // 0x1cded58a4
    x0 = x20 // 0x1cded58a8
    swift_arrayDestroy(x0, x1, x2) // 0x1cded58ac
    x0 = x21 // 0x1cded58b0
    x29 = restoreFramePointerAndStackPointer() // 0x1cded58b4
    (x29, x30) = loadPair(stackAddress(0x50)) // 0x1cded58b8
    (x20, x19) = loadPair(stackAddress(0x40)) // 0x1cded58bc
    (x22, x21) = loadPair(stackAddress(0x30)) // 0x1cded58c0
    (x24, x23) = loadPair(stackAddress(0x20)) // 0x1cded58c4
    (x26, x25) = loadPair(stackAddress(0x10)) // 0x1cded58c8
    (x28, x27) = loadPair(stackAddress(0x0)) // 0x1cded58cc
    return authenticatedReturn(x0) // 0x1cded58d0
    } // 0x1cded58d0
}
#endif
