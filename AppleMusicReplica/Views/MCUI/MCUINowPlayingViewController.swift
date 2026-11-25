// 0x1ce23ba14
// 0x1ce24c254, 0x1ce24c9a4
// 0x1ce24c254, 0x1ce24c570, 0x1ce24c5d4
// 0x1ce24c640, 0x1ce24c67c, 0x1ce24c728
// 0x1ce24c7b0, 0x1ce24c7f4, 0x1ce24c838
// 0x1ce24c8ec, 0x1ce24c968, 0x1ce24c9a4
// 0x1ce24c5cc
// 0x1ce1bd540, 0x1ce1bff58
// 0x1ce1c2560
// 0x1ce1bd540, 0x1ce1bc360, 0x1ce1bd4b0
// 0x1ce24b0b4, 0x1ce24b1a0, 0x1ce24b21c
// 0x1ce24b2d8
import SwiftUI
import UIKit
import Combine
import os
import CoreVideo

extension MCUI {
    // 0x1ce24c5d4
    fileprivate final class PassthroughView: UIView {
        // 0x1ce1bd468
        var onWindowReceived: (() -> Void)? {
            didSet {
                if window != nil {
                    onWindowReceived?()                              // 0x1ce1bd4e0
                    onWindowReceived = nil                           // 0x1ce1bd518
                }
            }
        }
        var onWindowChanged: ((UIWindow?) -> Void)?
        // 0x1cdeec620
        override init(frame: CGRect) {
            onWindowReceived = nil
            onWindowChanged = nil
            super.init(frame: frame)
        }
        required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }   // 0x1ce1bd540, 0x1ce1bd570
        // 0x1ce1bd540
        // 0x1ce1bd814

        // 0x1ce1bd5bc, 0x1ce1bd6b8
        override func didMoveToWindow() {
            super.didMoveToWindow()                                 // 0x1ce1bd5f0
            if window != nil {                                      // 0x1ce1bd5f8
                onWindowReceived?()                                 // 0x1ce1bd618..0x1ce1bd634
                onWindowReceived = nil   // 0x1ce1bd650, 0x1ce1bd468
            }
            onWindowChanged?(window)                                // 0x1ce1bd660..0x1ce1bd690
        }

        // 0x1ce1bd700
        override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
            if mcuiViewIgnoresTouchEvents(self) { return nil }   // 0x1ce1bd738
            let hit = super.hitTest(point, with: event)             // 0x1ce1bd770
            guard let hit else { return nil }                       // 0x1ce1bd780
            if hit == self { return nil }   // 0x1ce1bd7a8
            return hit
        }
    }
}

extension MCUI {
    // 0x1ce24c640
    // 0x1ce23ba14
    // 0x1ce1bd9d4
    // 0x1ce1bd868, 0x1ce1bda04
    final class GeometryTrackingView: UIView {
        let onGeometryChanged: @MainActor (UIView) -> Void                  // 0x1ce1b5ee0

        init(onGeometryChanged: @escaping @MainActor (UIView) -> Void) {    // 0x1ce1b5e98..0x1ce1b5ee0
            self.onGeometryChanged = onGeometryChanged
            super.init(frame: .zero)                                        // 0x1ce1b5ee8..0x1ce1b5f0c
        }

        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented", file: "MediaCoreUI/NowPlayingViewController.swift", line: 1229)  // 0x1ce1bd868
        }

        // 0x1ce1bd8c4, 0x1ce1bd8dc
        override func safeAreaInsetsDidChange() {
            super.safeAreaInsetsDidChange()                                 // 0x1ce1bd918
            onGeometryChanged(self)                                         // 0x1ce1bd934
        }

        // 0x1ce1bd8d0, 0x1ce1bd8dc
        override func layoutSubviews() {
            super.layoutSubviews()                                          // 0x1ce1bd918
            onGeometryChanged(self)                                         // 0x1ce1bd934
        }

        // 0x1ce1bd950
        override func didMoveToWindow() {
            super.didMoveToWindow()                                         // 0x1ce1bd988
            if window != nil { onGeometryChanged(self) }                    // 0x1ce1bd990..0x1ce1bd9bc
        }
    }
}

protocol NowPlayingViewControllerDelegate: AnyObject {
#if MCUI_NEEDS_NPVM
    func willTransition(from: MCUI.NPVM.PlayerStyle, to: MCUI.NPVM.PlayerStyle, animated: Bool)  // 0x1ce0b91a0
    func didTransition(from: MCUI.NPVM.PlayerStyle, to: MCUI.NPVM.PlayerStyle, animated: Bool)  // 0x1ce0b9498
    func didUpdateSelectedContent(from: MCUI.NPVM.NowPlayingHostedContentID?, to: MCUI.NPVM.NowPlayingHostedContentID?)  // 0x1ce1b5180
#endif
}

extension MCUI {
    // 0x1ce24c838
    class ContentViewController: UIViewController {
#if MCUI_NEEDS_NPVM
        // 0x1ce23e0cc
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
            fatalError("init(coder:) has not been implemented")   // 0x1ce1bfb20
        }

        // 0x1ce1bfe4c, 0x1ce1bfb68
        override func viewWillTransition(to size: CGSize, with coordinator: UIViewControllerTransitionCoordinator) {
            super.viewWillTransition(to: size, with: coordinator)   // 0x1ce1bfbbc
            if isActive {   // 0x1ce1bfbc0, 0x1ce1bfbe8
                windowProperties.isViewTransitioning = true   // 0x1ce1bfbf8, 0x1ce1bfc74, 0x1cdfaf9bc, 0x1ce1bfca4, 0x1ce217b58
                coordinator.animate(alongsideTransition: nil) { [self] _ in   // 0x1ce1bfd40, 0x1ce1c16f0, 0x1ce1bfd68
                    windowProperties.isViewTransitioning = false   // 0x1ce1bfd8c, 0x1ce1bfe34, 0x1ce217b58
                }
            }
        }
#endif
        var contentView: UIView? {   // 0x1e6368e30
            didSet {
                fn_1ce1bfa5c(oldValue)                              // 0x1ce1b59c0
            }
        }
        // 0x1ce1bfa5c
        func fn_1ce1bfa5c(_ oldValue: UIView?) {
            oldValue?.removeFromSuperview()                     // 0x1ce1bfa70
            if let contentView { view.addSubview(contentView) } // 0x1ce1bfa7c..0x1ce1bfaa8
        }
        var backdropView: UIView? {   // 0x1ce1bdf84
            didSet {
                oldValue?.removeFromSuperview()                     // 0x1ce1bdfbc
                if let backdropView { view.addSubview(backdropView) } // 0x1ce1bdfc0..0x1ce1bdfec
            }
        }
        // 0x1ce1bfecc
        // 0x1ce1bfae8
        // 0x1ce1bfb68
        // 0x1ce1bff58
    }

    // 0x1ce24c728
    final class CollapsedTabAccessoryViewController: ContentViewController {
        // 0x1ce1bde84
        override func loadView() {
            view = PassthroughView(frame: .zero)   // 0x1ce1bde9c, 0x1cdeec5fc, 0x1e7905838, 0x1ce1bdecc
        }
#if MCUI_NEEDS_MCUI
        var miniPlayerContainer: MiniPlayerContainer   // 0x1e6368d88
        weak var presentationViewModel: NPVM.Presentation?   // 0x1e6368d90
#if MCUI_NEEDS_NPVM
        // 0x1cdeecbec
        init(windowProperties: NPVM.WindowProperties, tabController: UITabBarController?, presentationViewModel: NPVM.Presentation?) {
            miniPlayerContainer = MiniPlayerContainer(tabController: tabController, windowProperties: windowProperties)
            super.init(windowProperties: windowProperties)
            self.presentationViewModel = presentationViewModel
        }
        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")   // 0x1ce1bfae8, 0x1ce1bfb20
        }
        // 0x1ce1bdc94, 0x1ce1bdcb0
        override var isActive: Bool {
            get { miniPlayerContainer.isActive }
            set { miniPlayerContainer.isActive = newValue }
        }
#endif

        // 0x1ce1bdd90
        override func fn_1ce1bfa5c(_ oldValue: UIView?) {
            miniPlayerContainer.contentView = contentView               // 0x1ce1bdda0..0x1ce1bddc4
        }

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
            container.resetIsInstallingTask = Task { @MainActor [container] in   // 0x1cdebdc5c, 0x1cdebde28, 0x1ce1c3144, 0x1ce1be158
                try? await Task.sleep(for: .seconds(0.5), clock: .continuous)   // 0x1ce1be278, 0x1ce1be324, 0x1ce1be3dc
                if !Task.isCancelled { container.isInstalling = false }   // 0x1ce1be47c, 0x1ce1be490, 0x1ce1be51c, 0x1ce1be530
            }
            let accessory = UITabAccessory(contentView: container)   // 0x1cdebde2c, 0x1cdebde3c
            tabController.setBottomAccessory(accessory, animated: animated)   // 0x1cdebde44, 0x1cdebde50
            presentationViewModel?.isMiniPlayerInstalled = true     // 0x1cdebde5c..0x1cdebdf34
        }
#endif
        // 0x1ce1bdf38
    }

    // 0x1ce24c7b0
    final class MiniPlayerContainer: UIView {
#if MCUI_NEEDS_MCUI
        weak var windowProperties: NPVM.WindowProperties?               // 0x1ce1c2570..0x1ce1c2580
#endif
        var hidesBackground = false {                              // 0x1ce1c2584..0x1ce1c258c
            didSet {
                guard hidesBackground != oldValue else { return }   // 0x1ce1baac4
                if hidesBackground {
                    stashedBackground = _background()               // 0x1ce1baad4, 0x1ce1bab10
                    _setBackground(nil)                             // 0x1ce1bab2c
                } else {
                    _setBackground(stashedBackground)               // 0x1ce1bab74, 0x1ce1bab7c
                    stashedBackground = nil                         // 0x1ce1babb0
                }
            }
        }
        var stashedBackground: Any?   // 0x1ce1c2590, 0x1ce1c25a4, 0x18666038c
        var isActive = false                                       // 0x1ce1c25a8..0x1ce1c25b0
        weak var tabController: UITabBarController?   // 0x1ce1c25b4, 0x1ce1c25c4
        var subscriptions: Set<AnyCancellable> = []   // 0x1ce1c25c8, 0x1ce1c25d8
        var isInstalling = false                                   // 0x1ce1c25dc..0x1ce1c25e4
        var resetIsInstallingTask: Task<Void, Never>?   // 0x1ce1c25e8, 0x1ce1c25f0

        // 0x1ce1bdccc
        @available(iOS 26.0, *)
        func fn_1ce1bdccc(_ animated: Bool) {
            resetIsInstallingTask?.cancel()                        // 0x1ce1bdcec..0x1ce1bdd1c
            isInstalling = false                                   // 0x1ce1bdd24..0x1ce1bdd2c
            tabController?.setBottomAccessory(nil, animated: animated) // 0x1ce1bdd30..0x1ce1bdd50
        }

        // 0x1ce1be0dc
        // 0x1ce1c3318, 0x1ce1c331c, 0x1cdf1f7f8, 0x1ce1be060
        private func clampedSize(_ size: CGSize) -> CGSize {        // 0x1ce1be060
            var width = size.width
            if width <= 374 { width += -32 }                        // 0x1ce1be06c..0x1ce1be090
            else if width <= 726 { width += -40 }                   // 0x1ce1be080..0x1ce1be098
            else { width += -68 }                                   // 0x1ce1be088
            if width > 690 { width = 690 }   // 0x1ce1be0b0
            if width <= 400 { width = 400 }   // 0x1ce1be0c0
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
        // 0x1ce1be570
        // 0x1ce1be02c, 0x1ce1c2560
        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")   // 0x1ce1c2600, 0x1ce1c2644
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
            let position: MCUI.NowPlayingMiniPlayerPosition? = environment == 2 ? .regular : (environment == 3 ? .inline : nil) // 0x1cdeb2b94
            windowProperties.miniPlayerHorizontalSizeClass = UserInterfaceSizeClass(traitCollection.horizontalSizeClass) // 0x1cdeb2bc0
            if traitCollection.horizontalSizeClass == .compact {    // 0x1cdeb2be8
                if isInstalling { windowProperties.fn_1cdff1384(animated: false, size: CGSize(width: containerWidth, height: containerHeight), position: position); return } // 0x1cdeb2c20
                if (windowProperties.miniPlayerContainerSize.width != 0 || windowProperties.miniPlayerContainerSize.height != 0) && (containerWidth != 0 || containerHeight != 0) && !windowProperties.isInteractivelyResizing && !windowProperties.isViewTransitioning { // 0x1cdeb2cdc
                    withAnimation(MCUI.global_1e790c390) {          // 0x1cdeb2d2c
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
        var contentView: UIView? {   // 0x1ce1bddd4
            didSet {
                if let oldValue, oldValue.isDescendant(of: self) {  // 0x1ce1bde10
                    oldValue.removeFromSuperview()                  // 0x1ce1bde1c
                }
                if let contentView {                                // 0x1ce1bde20
                    contentView._clearSafeAreaInsets()   // 0x1ce1bde30
                    addSubview(contentView)                         // 0x1ce1bde3c
                }
            }
        }
    }

    // 0x1ce24c7f4
    final class ExpandedViewController: ContentViewController {
        var subscriptions: Set<AnyCancellable> = []                 // 0x1ce1bf870
        var onCollapseBegan: ((Bool) -> Void)?
        var onCollapseEnded: ((Bool) -> Void)?
        lazy var sheetGlass: _UIViewGlass = {                        // 0x1ce1bf7f0
            let glass = _UIViewGlass(variant: 0, smoothness: 6)
            glass.setFlexible(true)
            return glass
        }()
        lazy var companionGlassView: UIView = {                      // 0x1ce1bf778
            let view = UIView()
            view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            return view
        }()

        // 0x1ce1bf194
        func fn_1ce1bf194() {
            fn_1ce1be690()
        }

        // 0x1ce1be690
        func fn_1ce1be690() {
            super.viewDidLoad()   // 0x1ce1be7c8
            registerForTraitChanges([UITraitAccessibilityContrast.self]) { (viewController: Self, _: UITraitCollection) in   // 0x1ce1be800, 0x1ce1be834, 0x1ce1c16ec
                viewController.setNeedsStatusBarAppearanceUpdate()   // 0x1ce1c16ec
            }
#if MCUI_NEEDS_NPVM
            let windowProperties = self.windowProperties   // 0x1ce1be84c
            let padding = Observations { windowProperties.miniPlayerContainerSize }   // 0x1ce1be854
            // 0x1ce217bc8
            // 0x1ce217bd8
            // 0x1ce217be0
            let task = Task { @MainActor [weak self] in   // 0x1ce1be8c8
                for await _ in padding {   // 0x1ce1bedf0
                    self?.fn_1ce1bef9c()   // 0x1ce1beea0
                }
            }
            _ = subscriptions.insert(AnyCancellable { task.cancel() })   // 0x1ce1be97c, 0x1ce1beb5c, 0x1cdf5f538, 0x1ce074d08
#endif
        }

        // 0x1ce1bf194, 0x1ce1be834
        override func viewDidLoad() {
            fn_1ce1be690()
        }

        // 0x1ce1bef9c
        func fn_1ce1bef9c() {
#if MCUI_NEEDS_NPVM
            if let sheet = sheetPresentationController {
                sheet._setCornerRadius(forPresentationAndDismissal: windowProperties.miniPlayerContainerSize.height * 0.5)
            }
#endif
        }

        // 0x1ce1bf650, 0x1ce1bf1dc
        var lastSeenBounds: CGRect = .zero   // 0x1e6368de8
#if MCUI_NEEDS_NPVM
        override func viewDidLayoutSubviews() {
            super.viewDidLayoutSubviews()   // 0x1ce1bf224
            // 0x1ce1bf4b8, 0x1ce1bf228
            if let window = view.window, let contentView {   // 0x1ce1bf4e4, 0x1ce1bf520, 0x1e6368e30
                let x = (window.frame.width - view.bounds.width) * -0.5   // 0x1ce1bf58c
                contentView.frame = CGRect(x: x, y: 0, width: window.frame.width, height: window.frame.height)   // 0x1ce1bf5d8, 0x1ce1bf5e8
            }
            if !CGRectEqualToRect(lastSeenBounds, view.bounds) {   // 0x1ce1bf290, 0x1ce1bf4a4
                if let backdropView {   // 0x1e6368e38
                    backdropView.frame = view.bounds                // 0x1ce1bf2c8..0x1ce1bf2f4
                }
            }
            lastSeenBounds = view.bounds   // 0x1ce1bf300, 0x1ce1bf32c
            let top = view.safeAreaInsets.top                       // 0x1ce1bf3b8..0x1ce1bf3d4
            if windowProperties.toolbarHeight != top {   // 0x1ce1bf3dc, 0x1e6362258, 0x1ce217b80
                windowProperties.toolbarHeight = top   // 0x1ce1bf3e4, 0x1ce1bf474, 0x1ce217b80
            }
        }
#endif

        // 0x1ce1bf698, 0x1ce1bf6c0
        override func viewWillDisappear(_ animated: Bool) {
            super.viewWillDisappear(animated)                       // 0x1ce1bf70c
            if isBeingDismissed { onCollapseBegan?(animated) }      // 0x1ce1bf714..0x1ce1bf744
        }
        // 0x1ce1bf6ac
        override func viewDidDisappear(_ animated: Bool) {
            super.viewDidDisappear(animated)
            if isBeingDismissed { onCollapseEnded?(animated) }
        }
        // 0x1ce1be63c
        override var preferredStatusBarStyle: UIStatusBarStyle {
            traitCollection.accessibilityContrast != .high ? .lightContent : .default   // 0x1ce1be658, 0x1ce1be67c
        }
    }
}

#if MCUI_NEEDS_MCUI
extension MCUI {
    // 0x1ce24c968, 0x1ce24c9a4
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

// 0x1ce24c570
// 0x1ce1e6bc8, 0x1ce1bc9c8, 0x1ce1bbe1c
// 0x1ce1bc974, 0x1ce1bca08, 0x1e6368cc8, 0x1e6368cd0, 0x1e6368cd8

extension MCUI {
    // 0x1ce24c254
    // 0x1ce24c254
    // 0x1ce1c1b78
    // 0x1ce1c2500
    // 0x1ce24c254, 0x800000d0
    // 0x1ce1e62b8
    // 0x1ce1b57b0, 0x1ce1bb9bc, 0x1cdeec3b8, 0x1cdeed1f4, 0x1cdec7368
    // 0x1ce1ba8e8, 0x1ce1babd0
    // 0x1ce1ba86c, 0x1ce1b81f4
    // 0x1ce1bb528
    // 0x1ce1baf98
    // 0x1ce1bb804
    // 0x1ce1bb900
    // 0x1ce1bb684
    // 0x1ce1bba9c
    // 0x1ce1b3fb8, 0x1ce1b3fcc, 0x1ce1b3fe0, 0x1cdee4964, 0x1ce1b4ec8, 0x1ce1b4efc
    // 0x1ce1b3d68, 0x1ce1b57d8, 0x1ce1b5d44, 0x1ce1b5de8, 0x1ce1b5df8
    // 0x1ce1b6060, 0x1ce1b611c, 0x1ce1b612c, 0x1cdee1050, 0x1cdee0d48
    // 0x1ce1b61b0, 0x1ce1b61e8, 0x1ce1b74bc, 0x1ce1b74d0, 0x1ce1b825c
    // 0x1ce1b8270, 0x1ce1b8e0c, 0x1ce1b9694, 0x1ce1b9b08, 0x1ce1b9f0c
    // 0x1ce1ba13c, 0x1cdee76c8, 0x1ce1ba3b8, 0x1ce1ba3cc, 0x1cdeec340
    // 0x1cdeeddac, 0x1ce1ba620, 0x1ce1ba760, 0x1ce1ba774
    // 0x1ce1ba788, 0x1ce1bac2c, 0x1ce1bad04, 0x1ce1baeb8, 0x1ce1baf24
    // 0x1ce1bb020, 0x1ce1bb5a0, 0x1ce1bb720, 0x1ce1bb81c
    // 0x1ce1b35e4
    // 0x1ce1b3b44, 0x1ce1b4094, 0x1ce24c67c
    // 0x1ce1ba620, 0x1ce1ba3cc
    // 0x1ce1ba75c
    // 0x1ce217cb0
    // 0x1ce1b9f0c
    // 0x1ce217cd8
    //     if presentation.playerStyle (+0x12) == 1 (.fullScreen) { return }                      // 0x1ce1ba014..0x1ce1ba020
    //     if <0x1ce1ba620> {                                                                      // 0x1ce1ba028
    //                     .transitionSpringParametersHighSpeed(false)                              // 0x1ce1ba03c..0x1ce1ba068
    //         let a = Animation.spring(response: p._response * 0.8 /* d @0x1ce1eb5c8 */, dampingFraction: p._dampingRatio, blendDuration: 0)  // 0x1ce1ba09c..0x1ce1ba0ac
    // 0x1ce1c2780, 0x1ce1ba0d8, 0x1ce1b35e4
    //     } else { presentation.playerStyle = .fullScreen /* setter 0x1cdf35360, byte 1 */ }        // 0x1ce1ba0e0..0x1ce1ba110
    // 0x1ce1c1d00, 0x1ce1ba8b0
    // 0x1ce1c1e00, 0x1ce1ba930, 0x1ce1bac2c
    // 0x1ce1bbe84, 0x1ce1c264c
    // 0x1ce1c36ec, 0x1ce1c310
    // 0x1ce1b5aa0, 0x1ce1b61e8, 0x1ce1b6a6c, 0x1ce1b6ea8, 0x1ce1b74d0
    // 0x1ce1b782c, 0x1ce1b7cf4, 0x1ce1b8270, 0x1ce1b8c38, 0x1ce1b8fc4, 0x1ce1b93e0
    // 0x1ce1b9694, 0x1ce1b9b08, 0x1ce1ba86c, 0x1ce1ba8e8, 0x1ce1babd0
    // 0x1ce1bb528, 0x1ce1bb918, 0x1ce1bb020, 0x1cded4854
    // 0x1ce24c67c, 0x1ce1bdc4c, 0x1ce24c8ec
    // 0x1cdeb1434, 0x1cdeb174c
    // 0x1ce1be84c
}

#if MCUI_NEEDS_NPVM
@MainActor func port1cdf3f7f4(selfView: UIView, windowProperties: MCUI.NPVM.WindowProperties) -> MCUI.NPVM.DeviceMetrics {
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
    let topCandidate = max(rectA.minY, rectC.minY) - top   // 0x1cdf3fabc, 0x1cdf3facc
    let topMargin = max(topCandidate, topBase)

    let bottomCandidate = max(height - rectB.maxY, 8) - bottom   // 0x1cdf3faec
    let bottomMargin = d14 + bottomCandidate

    let layouts: [MCUI.DeviceMetricsLayout] = [.compact, .compactLandscape, .regular, .regularExtended]
#if DEBUG && MCUI_LIVE
    TouchLog.log("mcui metrics view=\(type(of: selfView)) size=\(width)x\(height) window=\(selfView.window?.bounds.size ?? .zero) safe=\(insets) mode=\(mode) sizeClass=\(sizeClass) grabber=\(grabber) leadingBar=\(rectA) bottomBar=\(rectB) trailingBar=\(rectC) margins=top \(topMargin) leading \(d15) bottom \(bottomMargin) trailing \(d13)")
#endif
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
    let insets1 = fn_1d01784d0(view, NSDirectionalRectEdge(rawValue: 2), extent: extent)   // 0x1cdfda4b4, 0x1cdfda4bc
    let rectA = fn_1cdeac8ec(bounds1, insets1)

    let bounds2 = view.bounds
    let insets2 = fn_1d01784d0(view, NSDirectionalRectEdge(rawValue: 4), extent: extent)   // 0x1cdfda538, 0x1cdfda540
    let rectB = fn_1cdeac8ec(bounds2, insets2)

    let bounds3 = view.bounds
    let insets3 = fn_1d01784d0(view, NSDirectionalRectEdge(rawValue: 8), extent: extent)   // 0x1cdfda5b8, 0x1cdfda5c0
    let rectC = fn_1cdeac8ec(bounds3, insets3)
    return (rectA, rectB, rectC)
}

// 0x1d01784d0, 0x1862b3a64, 0x1d01784b0, 0x1849c0b28, 0x186254e44
func fn_1d01784d0(_ view: UIView, _ edge: NSDirectionalRectEdge, extent: CGFloat) -> UIEdgeInsets {
    precondition([1, 2, 4, 8].contains(edge.rawValue))                       // 0x1862b3a64
    precondition(extent >= 0)                                                 // 0x1862b3a80
    let rectEdge = mcuiUIRectEdgeFromDirectionalRectEdge!(edge.rawValue, view._shouldReverseLayoutDirection())   // 0x1849c0b30, 0x1849c0b3c
    return view._edgeInsetsForBarLayoutRegion(on: UIRectEdge(rawValue: rectEdge), withExtent: extent)   // 0x1849c0bfc
}

// 0x18569a040
private let mcuiUIRectEdgeFromDirectionalRectEdge = privateSymbol("_UIRectEdgeFromDirectionalRectEdge", as: (@convention(c) (UInt, Bool) -> UInt).self)


func uiEnhancedLandscapeEnabled() -> Bool {
    mcuiUIEnhancedLandscapeEnabled!()
}


// 0x1cdf5b094
@MainActor func fn_1cdf5b094(_ backgroundArtwork: MCUI.NPVM.BackgroundArtwork) {
    if backgroundArtwork._snapshotImage != nil {
        MCUI.nowPlayingLogger.log(level: .default, "[BackgroundArtwork] clearing existing snapshot image")   // 0x1cdf5b2a4
        if backgroundArtwork._snapshotImage != nil {                                                        // 0x1cdf5b35c
            backgroundArtwork._snapshotImage = nil                                                          // 0x1cdf5b3b8
        }
    }
    if backgroundArtwork.snapshotTask != nil {                                                              // 0x1cdf5b3c4
        MCUI.nowPlayingLogger.log(level: .default, "[BackgroundArtwork] cancelling in-progress snapshot task")  // 0x1cdf5b44c
        backgroundArtwork.snapshotTask?.cancel()                                                            // 0x1cdf5b4c0
        backgroundArtwork.snapshotTask = nil                                                                // 0x1cdf5b4fc
    }
    guard let snapshotter = backgroundArtwork.snapshotter else { return }                                   // 0x1cdf5b508
    guard let inputs = backgroundArtwork.snapshotInputs else { return }                                     // 0x1cdf5b544
    MCUI.nowPlayingLogger.log(level: .default, "[BackgroundArtwork] taking new snapshot for inputs: \n\(fn_1cdf5e4ac(inputs))  ")   // 0x1cdf5b690
    backgroundArtwork.snapshotTask = Task { @MainActor [weak backgroundArtwork] in                          // 0x1cdf5b938, 0x1ce1ee8f8, 0x1cdf5dbf4
        let image = await snapshotter.fn_1ce1bca6c(inputs)                                                 // 0x1cdf5dda0
        guard let backgroundArtwork else { return }                                                         // 0x1cdf5df2c
        if Task.isCancelled { return }                                                                      // 0x1cdf5df38
        MCUI.nowPlayingLogger.log(level: .default, "[BackgroundArtwork] updating new snapshot image (\(image)) for inputs:\n\(fn_1cdf5e4ac(inputs))")   // 0x1cdf5e0ac
        backgroundArtwork._snapshotImage = image                                                            // 0x1cdf5af4c
        backgroundArtwork.snapshotTask = nil                                                                // 0x1cdf5e15c
    }
}

// 0x1cdf5e4ac
func fn_1cdf5e4ac(_ a: MCUI.NPVM.BackgroundArtworkSnapshotInputs) -> String {
    var out = "image: "
    out += a.image.description
    out += "\nvariant: "
    out += String(describing: a.variant)
    out += "\nviewGeometry: \n    size: "  // 0x1cdf5e5a0
    var size = "<w: "
    size += a.viewGeometry.size.width.description
    size += "; h: "
    size += a.viewGeometry.size.height.description
    size += ">"
    out += size
    out += "\n    safeAreaInsets: "
    out += String(describing: a.viewGeometry.safeAreaInsets)
    out += "\n    layoutMargins: "
    out += String(describing: a.viewGeometry.layoutMargins)
    return out
}

// 0x1cdee4964
@MainActor func fn_1cdee4964<Controller: MCUI.NowPlayingController>(_ owner: MCUI.NowPlayingViewController<Controller>) -> MCUI.NowPlayingVideoPlayerDelegate {
    owner.videoPlayerDelegate
}

// 0x1ce1b5aa0
func fn_1ce1b5aa0<Controller: MCUI.NowPlayingController>(_ value: Bool, _ owner: MCUI.NowPlayingViewController<Controller>, _ hostingController: UIViewController) {
    if value == hostingController.view!._safeAreaInsetsFrozen {                                    // 0x1ce1b5b98
        return
    }
    MCUI.nowPlayingLogger.log(level: .default, "Handling fullscreen video change by freezing safe area insets. Frozen=\(value)")  // 0x1ce1b5bf4
    owner.geometryTrackingView._setSafeAreaInsetsFrozen(value)                                     // 0x1ce1b5c98
    if !value {                                                                                    // 0x1ce1b5ca4
        hostingController.view!._setViewDelegateContentOverlayInsetsAreClean(false)                // 0x1ce1b5cc0
    }
    hostingController.view!._setSafeAreaInsetsFrozen(value)                                        // 0x1ce1b5ce4
}

extension MCUI {
    // 0x1cdff28c4, 0x1cdfb492c
    static let global_1e790c390: Animation = .interpolatingSpring(mass: 1, stiffness: 350, damping: 40)
}

#if MCUI_NEEDS_NPVM
extension MCUI.NPVM.WindowProperties {
    // 0x1cdff1384
    func fn_1cdff1384(animated: Bool, size: CGSize, position: MCUI.NowPlayingMiniPlayerPosition?) {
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
    protocol PointContainable {}

    // 0x1ce24c254
    class NowPlayingViewController<Controller: NowPlayingController>: UIViewController, UIContextMenuInteractionDelegate, UIViewControllerTransitioningDelegate, UISheetPresentationControllerDelegate {
        var nowPlayingController: Controller                                    // 0x1cded4bb4
        lazy var videoPlayerDelegate: NowPlayingVideoPlayerDelegate = NowPlayingVideoPlayerDelegate( // 0x1cdee4964, 0x1cdee4aa8
            viewModel: nowPlayingController.viewModel,                                  // 0x1cdee4a0c
            windowSceneProvider: NowPlayingViewControllerProxy(viewController: self),   // 0x1cdee4a2c
            becomeFirstResponder: { [weak self] in _ = self }                           // 0x1ce1b3ff4
        )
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
        var miniPlayerAccessoryControlsGeometry: (any PointContainable)?        // 0x1cded4ba8

        init(nowPlayingController: Controller) {
            uiHostingController = nil                                           // 0x1cded4a94
            collapsedVC = nil                                                   // 0x1cded4aa0
            expandedVC = nil                                                    // 0x1cded4aac
            subscriptions = []                                                  // 0x1cded4ac0
            routeObserver = NowPlayingRouteObserver()                           // 0x1cded4ae8
            // 0x1cded4af4
            delegate = nil                                                      // 0x1cded4b0c
            contextMenuInteraction = nil                                        // 0x1cded4b18
            hostingViewController = nil                                         // 0x1cded4b2c
            // 0x1cded4b38
            deferredMiniPlayerChange = nil                                      // 0x1cded4b48
            dismissalCancellationAnimator = nil                                 // 0x1cded4b54
            videoFullscreenObserver = nil                                       // 0x1cded4b60
            backdropView = nil                                                  // 0x1cded4b6c
            tabBarSnapshot = nil                                                // 0x1cded4b78
            miniPlayerSnapshotView = nil                                        // 0x1cded4b84
            miniPlayerAccessoryControlsGeometry = nil                           // 0x1cded4ba8
            self.nowPlayingController = nowPlayingController                    // 0x1cded4bb4
            super.init(nibName: nil, bundle: nil)                               // 0x1cded4c14
            let viewModel = nowPlayingController.viewModel                      // 0x1cded4c40
            let backgroundArtwork = viewModel.backgroundArtwork                 // 0x1cded4c54
            backgroundArtwork.snapshotter = self                                // 0x1cded4c74
            fn_1cdf5b094(backgroundArtwork)                                     // 0x1cded4c80
            nowPlayingController.viewModel.pendingTransition                    // 0x1cded4cb8
                .sink { [weak self, nowPlayingController] destination in        // 0x1cded4da0
                    self?.fn_1ce1b4f9c(destination, nowPlayingController)       // 0x1ce1c2b78
                }
                .store(in: &subscriptions)                                      // 0x1cded4ddc
            viewModel.hostedContent.displayedContentSubject                     // 0x1cded4e14
                .receive(on: DispatchQueue.main)                                // 0x1cded4f14
                .sink { [weak self] value in self?.fn_1ce1b50dc(value.0, value.1) }   // 0x1ce1c2b84
                .store(in: &subscriptions)                                      // 0x1cded50d8
            NotificationCenter.default                                          // 0x1cded50f8
                .publisher(for: ._UIWindowSceneDidBeginLiveResize, object: nil) // 0x1cded5124
                .receive(on: DispatchQueue.main)                                // 0x1cded51e4
                .sink { [weak self] notification in self?.fn_1ce1b51a8(notification) }   // 0x1ce1c2bbc
                .store(in: &subscriptions)                                      // 0x1cded5320
            NotificationCenter.default                                          // 0x1cded5338
                .publisher(for: ._UIWindowSceneDidEndLiveResize, object: nil)   // 0x1cded535c
                .receive(on: DispatchQueue.main)                                // 0x1cded53dc
                .sink { [weak self] notification in self?.fn_1ce1b5404(notification) }   // 0x1ce1c2bc8
                .store(in: &subscriptions)                                      // 0x1cded54e0
            _ = registerForTraitChanges([UITraitUserInterfaceStyle.self]) { (self: Self, previousTraitCollection: UITraitCollection) in   // 0x1cded54f0
                self.fn_1ce1b5660(previousTraitCollection)                      // 0x1ce1c2c0c
            }
            _ = registerForTraitChanges([UITraitAccessibilityContrast.self]) { (self: Self, _: UITraitCollection) in   // 0x1cded55c0
                self.fn_1ce1c19c8()                                             // 0x1ce1c2c24
            }
            viewModel.artwork.fn_1cded617c(traitCollection.accessibilityContrast)   // 0x1cded56a4
            _ = registerForTraitChanges([UITraitPreferredContentSizeCategory.self]) { (self: Self, _: UITraitCollection) in   // 0x1cded56c4
                self.fn_1ce1c1a8c()                                             // 0x1ce1c2c28
            }
            viewModel.artwork.fn_1cdeec1e4(traitCollection.preferredContentSizeCategory.isAccessibilityCategory)   // 0x1cded57b8
            if let firstItemID = nowPlayingController.hostedContent.firstItemID {   // 0x1cded57e0
                viewModel.hostedContent.fn_1cdff9710(firstItemID)               // 0x1cded5820
            }
            fn_1cdeea448([\MCUI.Features.Type.fn_1cded5908, \MCUI.Features.Type.fn_1cded5938])   // 0x1cded5884
        }

        // 0x1cdeec3b8
        override func loadView() {
            // 0x1cdeec438
            let passthroughView = PassthroughView(frame: .zero)
            // 0x1cdeec460
            passthroughView.onWindowReceived = { [weak self] in
                // 0x1ce1c2d24
                self?.fn_1ce1b4094()
            }
            // 0x1cdeec484
            passthroughView.onWindowChanged = { [weak self] window in
                // 0x1ce1c2d30
                // 0x1ce1b4e6c
                self?.fn_1ce1b6060(window)
            }
            // 0x1cdeec560
            view = passthroughView
            // 0x1cdeec564
            backdropView = fn_1cdeea6d4(nowPlayingController.viewModel)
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
            let rootView = NowPlayingView<Controller>()                         // 0x1cdeecdfc
                .fn_1cdfbfa54(nowPlayingController, routeObserver, NowPlayingViewControllerProxy<Controller>(viewController: self), nil, nil, nil)   // 0x1cdeece08, 0x1cdeece24, 0x1cdeece5c
                .modifier(HostedScenePhaseSupport())                            // 0x1cdeece94, 0x1cdeecebc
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
            fn_1ce1b8e0c()
            // 0x1cdeecf94
            if nowPlayingController.miniPlayerContextInteractionDelegate != nil {
                // 0x1cdeecfb0
                let interaction = UIContextMenuInteraction(delegate: self)
                // 0x1cdeecfdc
                collapsedVC!.miniPlayerContainer.addInteraction(interaction)
                // 0x1cdeecfec
                contextMenuInteraction = interaction
            }
            let statePublisher: CurrentValueSubject<Bool, Never> = fn_1cdee4964(self).isVideoFullscreenSubject // 0x1cdeed00c
            statePublisher // 0x1cdeed084
                .removeDuplicates() // 0x1cdeed084
                .sink { [weak self] value in if let owner = self { fn_1ce1b5aa0(value, owner, hostingController) } } // 0x1cdeed134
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
            fatalError("init(coder:) has not been implemented")   // 0x1ce1c1b78, 0x1ce1c1cac
        }

        // 0x1ce1bb528
        func contextMenuInteraction(_ interaction: UIContextMenuInteraction, configurationForMenuAtLocation location: CGPoint) -> UIContextMenuConfiguration? {
            fn_1ce1bb020(interaction, location)
        }

        // 0x1ce1bb020
        func fn_1ce1bb020(_ interaction: UIContextMenuInteraction, _ location: CGPoint) -> UIContextMenuConfiguration? {
            var excludedTap = false
            if let geometries = miniPlayerAccessoryControlsGeometry as? MCUI.TapExcludedGeometries {
                if (geometries.leadingAccessories ?? .zero).contains(location) {
                    excludedTap = true
                } else {
                    excludedTap = (geometries.trailingAccessories ?? .zero).contains(location)
                }
            }
            MCUI.nowPlayingLogger.log(level: .default, "Mini player requested to show context menu preview for touch at \(String(describing: location), privacy: .public). Will expand = \(!excludedTap) based on excluded tap")
            if excludedTap {
                return nil
            }
            guard let interactionDelegate = nowPlayingController.miniPlayerContextInteractionDelegate else {
                return nil
            }
            return interactionDelegate.contextMenuInteraction(interaction, configurationForMenuAtLocation: location)
        }

        // 0x1ce1b8e0c
        func fn_1ce1b8e0c() {
            // 0x1ce1c28c8
            expandedVC!.onCollapseBegan = { [weak self] animated in
                self?.fn_1ce1b8fc4(animated)
            }
            // 0x1ce1c28d4
            expandedVC!.onCollapseEnded = { [weak self, controller = nowPlayingController] animated in
                MCUI.nowPlayingLogger.log("NowPlayingViewController detected collapse ended")
                self?.fn_1ce1b93e0(animated, controller)
            }
        }

        // 0x1ce1b8fc4
        func fn_1ce1b8fc4(_ animated: Bool) {
            // 0x1ce1b9178
            if !animated {
                if let d = delegate {
                    d.willTransition(from: .fullScreen, to: .mini, animated: false)   // 0x1ce1b91d0
                }
            }
            // 0x1ce1b91dc
            if let coordinator = expandedVC!.transitionCoordinator, coordinator.isInteractive {
                fn_1ce1b9b08()
                return
            }
            // 0x1ce1b9214
            let lifecycle = nowPlayingController.viewModel.lifecycle
            if lifecycle.transitionPhase == .collapsing {
                lifecycle.fn_1ce18f6c8(.collapsing)
            } else {
                lifecycle.transitionPhase = .collapsing
            }
            // 0x1ce1b930c
            if isMiniPlayerInstalled {
                let expanded = expandedVC!
                let collapsed = collapsedVC!
                let style = collapsed.miniPlayerContainer.traitCollection.userInterfaceStyle
                // 0x1ce1b9380
                expanded.fn_1ce1b6a6c(style, 1)
            }
            // 0x1ce1b9388
            fn_1ce1b9b08()
        }

        // 0x1ce1b93e0
        func fn_1ce1b93e0(_ animated: Bool, _ controller: Controller) {
            let lifecycle = controller.viewModel.lifecycle
            lifecycle.access(keyPath: \.transitionPhase)
            if lifecycle.transitionPhase == .collapsing {
                collapseToMiniBar(animated: animated)
            }
        }

        // 0x1cdeec340
        func fn_1cdeec340(_ removeTabBarSnapshot: Bool) {
            tabBarSnapshot?.removeFromSuperview()                    // 0x1cdeec358..0x1cdeec364
            if removeTabBarSnapshot { tabBarSnapshot = nil }          // 0x1cdeec368..0x1cdeec378
            miniPlayerSnapshotView?.removeFromSuperview()            // 0x1cdeec37c..0x1cdeec388
            miniPlayerSnapshotView = nil                             // 0x1cdeec38c..0x1cdeec398
        }

        // 0x1ce1ba620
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
            let windowProperties = nowPlayingController.viewModel.windowProperties    // 0x1ce1ba45c
            if let stored = windowProperties.deviceMetrics {
                return stored
            }
            let host: UIView
            if geometryTrackingView.window == nil {                                  // 0x1ce1ba514
                if let window = view.window {                                        // 0x1ce1ba574
                    host = window
                } else {
                    host = view                                                      // 0x1ce1ba604
                }
            } else {
                host = geometryTrackingView                                          // 0x1ce1ba538
            }
            let metricsWindowProperties = nowPlayingController.viewModel.windowProperties   // 0x1ce1ba5b8
            return port1cdf3f7f4(selfView: host, windowProperties: metricsWindowProperties)   // 0x1ce1ba5d8
        }
        // 0x1ce1b50dc
        func fn_1ce1b50dc(_ from: MCUI.NPVM.NowPlayingHostedContentID?, _ to: MCUI.NPVM.NowPlayingHostedContentID?) {
            delegate?.didUpdateSelectedContent(from: from, to: to)   // 0x1ce1b5180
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
                MCUI.fn_1ce1b35e4(a, 0) {                                    // 0x1ce1ba0d8
                    fn_1ce1c2780(self)                                       // 0x1ce1c2780
                }
            } else {
                presentation.playerStyle = .fullScreen                       // 0x1ce1ba0e0..0x1ce1ba110
            }
        }

        // 0x1ce1ba8e8
        func animationController(forPresented presented: UIViewController, presenting: UIViewController, source: UIViewController) -> (any UIViewControllerAnimatedTransitioning)? {
            fn_1ce1c1e00(presented)                                         // 0x1ce1ba930
        }

        // 0x1ce1babd0
        func animationController(forDismissed dismissed: UIViewController) -> (any UIViewControllerAnimatedTransitioning)? {
            fn_1ce1c1efc()                                                  // 0x1ce1babf8
        }

        // 0x1ce1ba86c
        func presentationController(_ presentationController: UIPresentationController, willPresentWithAdaptiveStyle style: UIModalPresentationStyle, transitionCoordinator: (any UIViewControllerTransitionCoordinator)?) {
            fn_1ce1c1d00(transitionCoordinator)                             // 0x1ce1ba8b0
        }

        // 0x1ce1b81f4
        func presentationControllerWillDismiss(_ presentationController: UIPresentationController) {
            fn_1ce1b74d0(presentationController)                            // 0x1ce1b822c
        }

        // 0x1ce24c570
        final class AnimationController: _UISheetAnimationController {
            var nowPlayingVC: NowPlayingViewController<Controller>   // 0x1e6368cc8, 0x1ce1bca08
            var completionBlocks: [(Bool) -> Void] = []   // 0x1e6368cd0
            var isPrepared: Bool = false   // 0x1e6368cd8
            // 0x1ce1bc9c8, 0x1ce1c2530
            // 0x1ce1ba7f4
            init(nowPlayingVC: NowPlayingViewController<Controller>) {
                self.nowPlayingVC = nowPlayingVC
                super.init()
            }

            // 0x1ce1bbe1c, 0x1ce1bbc4c
            override func interruptibleAnimator(using transitionContext: UIViewControllerContextTransitioning) -> UIViewImplicitlyAnimating {
                prepare(using: transitionContext)   // 0x1ce1bbc78, 0x1ce1bbcbc
                return super.interruptibleAnimator(using: transitionContext)   // 0x1ce1bbc90
            }

            // 0x1ce1bbcbc
            private func prepare(using transitionContext: UIViewControllerContextTransitioning) {
                guard !isPrepared else { return }                                // 0x1ce1bbd14
                // 0x1ce1bbd38, 0x1ce1bbd5c, 0x1ce1c264c, 0x1ce1bbe84
                addNoninteractiveAnimations { [weak self] in                     // 0x1ce1bbdf0
                    guard let self else { return }   // 0x1ce1bbec4, 0x1ce1bbed4
                    let host = self.nowPlayingVC   // 0x1ce1bbed8, 0x1ce1bbee4, 0x1e6368cc8
                    let reversed = self.isReversed                               // 0x1ce1bbef0
                    if !reversed {                                               // 0x1ce1bbefc
                        // 0x1e0160a20, 0x1e05ecd58, 0x1ce1bbf00, 0x1ce1bbf10
                        if let to = transitionContext.viewController(forKey: .to) {
                            if let npvc = to as? ContentViewController {   // 0x1ce1bbf34
                                if host.isMiniPlayerInstalled {   // 0x1ce1bbf40, 0x1ce1ba620
                                    UIView.performWithoutAnimation {   // 0x1ce1c26ec
                                        host.fn_1ce1b57ec(npvc)                  // 0x1ce1b57ec
                                    }
                                } else {
                                    npvc.view?._setViewDelegateContentOverlayInsetsAreClean(false)   // 0x1ce1bc080..0x1ce1bc09c
                                }
                            }
                        }
                    }
                    if !transitionContext.isInteractive {                        // 0x1ce1bc0b0, 0x1ce1bc0bc
                        host.fn_1ce1ba13c(!reversed)                         // 0x1ce1bc0c4
                    }
                    UIView.performWithoutAnimation {   // 0x1ce1bc1a0, 0x1ce1b3b44, 0x1cdf2b5d4, 0x1ce1c2658
                        host.fn_1ce1bc350()   // 0x1ce1bc350
                    }
                    UIView.performWithoutAnimation {   // 0x1ce1bc2a4, 0x1ce1b3b44, 0x1ce1c3310, 0x1ce1c26a0
                        host.fn_1ce1bc3c4(reversed: reversed, ctx: transitionContext) // 0x1ce1bc3c4
                    }
                }                                                                // 0x1ce1bc308
                isPrepared = true                                                // 0x1ce1bbdfc
            }

            // 0x1ce1bc974, 0x1ce1bc718
            override func animationEnded(_ transitionCompleted: Bool) {
                for block in completionBlocks { block(transitionCompleted) }   // 0x1ce1bc78c, 0x1ce1bc7c4
                completionBlocks = []   // 0x1ce1bc7d4, 0x1ce1bc7e4
#if DEBUG && MCUI_LIVE
                nowPlayingVC.logHostingPlacement("\(isReversed ? "close" : "open") animation end completed=\(transitionCompleted)")
#endif
                if isReversed {                                                  // 0x1ce1bc7ec
                    if transitionCompleted {   // 0x1ce1bc800
                        let lifecycle = nowPlayingVC.nowPlayingController.viewModel.lifecycle
                        if lifecycle.transitionPhase == .collapsing {   // 0x1ce217c80, 0x1ce1bc8c0
                            nowPlayingVC.collapseToMiniBar(animated: true)             // 0x1ce1bc8d8
                        }
                    }
                }
            }
        }

        // 0x1ce1b57ec, 0x1ce1c26ec, 0x1e790e898, 0x1e790e888, 0x1e790e880, 0x1e790e8a0
        // 0x1e790ea90
        // 0x1cdeee0bc, 0x1e6368e30
        // 0x1ce1bdf84
    }
}

// 0x1ee6b9720, 0x1ce217b40, 0x1ce1bd2f0
extension MCUI.NowPlayingViewController: MCUI.NPVM.BackgroundArtworkSnapshotter {
    // 0x1ce1bca6c, 0x1ce1bcbc8
    func fn_1ce1bca6c(_ inputs: MCUI.NPVM.BackgroundArtworkSnapshotInputs) async -> UIImage? {
        guard let window = view.window else { return nil }                                       // 0x1ce1bcc08, 0x1ce1bcc1c, 0x1ce1bcc34
        let signposter = MCUI.global_1e7906e40                                                   // 0x1ce1bcc38, 0x1ce1bcc60
        var signpost = MCUI.SingleFireSignpost(
            signposter: signposter,
            name: "Take Background Snapshot",                                                    // 0x1ce1bccb4
            id: signposter.makeSignpostID(),                                                     // 0x1ce1bcccc, 0x1ce1bccd4
            state: nil                                                                           // 0x1ce1bcc8c
        )
        signpost.begin(nil)                                                                      // 0x1ce1bccf0, 0x1ce1bcd04, 0x1cdebd834
        if MCUI.Features.fn_1cded5938.isEnabled {                                                // 0x1ce1bcd38, 0x1ce1bcd78, 0x1cdebcad8
            let image = await fn_1cdfbe794(inputs, window)                                       // 0x1ce1bce14
            signpost.end()                                                                       // 0x1ce1bd0e4, 0x1cdf6fc68
            return image                                                                         // 0x1ce1bd0f4
        }
        guard let screen = window.windowScene?.screen else {                                     // 0x1ce1bce28, 0x1ce1bce3c
            signpost.end()                                                                       // 0x1ce1bcf10, 0x1cdf6fc68
            return nil
        }
        let image = await fn_1ce09d178(inputs.image, CGRect(origin: .zero, size: inputs.viewGeometry.size), screen)   // 0x1ce1bce58, 0x1ce1bcf04
        signpost.end()                                                                           // 0x1ce1bd250
        return image
    }
}
#endif

// 0x1d0154b30
fileprivate func mcuiViewIgnoresTouchEvents(_ view: UIView) -> Bool { UIViewIgnoresTouchEvents(view) }

// 0x1d0178620
private let mcuiUIEnhancedLandscapeEnabled = privateSymbol("_UIEnhancedLandscapeEnabled", as: (@convention(c) () -> Bool).self)

// 0x1ce1ba75c
// 0x1ce1bfb68
// 0x1ce1be834, 0x1ce1bebf0
// 0x1ce1be690, 0x1ce1be830
// 0x1ce1be834 - 0x1ce1be844
// 0x1ce1e8ed0
// 0x1ce1c1000
// 0x1ce1be848 - 0x1ce1be850
    // 0x1e6368000
    // 0x1ce1be854 - 0x1ce1be864
    // 0x1ce1be86c - 0x1ce1be88c
    // 0x1e0169000
    // 0x1ce1be88c - 0x1ce1be8c4
    // 0x1ce1c1000
    // 0x1e0169000, 0x1e0168000
    // 0x1e0168000
    // 0x1ce1be8c8 - 0x1ce1be8ec
    // 0x1ce1be8ec - 0x1ce1be910

    // 0x1ce1be914 - 0x1ce1be934
    // 0x1ce1be934 - 0x1ce1be950
    // 0x1ce1be950 - 0x1ce1be978

    // 0x1ce1be97c - 0x1ce1be998
    // 0x1e6368000
    // 0x1ce1bebb8

    // 0x1ce1be99c - 0x1ce1be9d0

    // 0x1ce1be9d4 - 0x1ce1be9f0

    // 0x1ce1be9f4 - 0x1ce1bea08
    // 0x1ce1bea0c - 0x1ce1bea24

    // 0x1ce1bea28 - 0x1ce1bea44

    // 0x1ce1bea48 - 0x1ce1bea58

    // 0x1ce1bea5c, 0x1ce1beab0
    // 0x1ce1beab4, 0x1ce1beac8

    // 0x1ce1bead0 - 0x1ce1beae4

    // 0x1ce1beae8 - 0x1ce1beb14
    // 0x1ce1beb18 - 0x1ce1beb3c
    // 0x1e0169000

    // 0x1ce1beb44 - 0x1ce1beb58
    // 0x1cdebd834
    // 0x1e7913000, 0x1ce1f3000

    // 0x1ce1beb5c - 0x1ce1beb90
    // 0x1cdf5f000

    // 0x1ce1beb94 - 0x1ce1beba4
    // 0x1ce074d08
    // 0x1ce1be97c
    // 0x1ce1beba8 - 0x1ce1bebb0

    // 0x1ce1bebb4 - 0x1ce1bebb8
    // 0x1ce1be97c

    // 0x1ce1bebbc - 0x1ce1bebd0

    // 0x1ce1bebd4 - 0x1ce1bebf0

// 0x1ce1beb3c
// 0x1ce1beb5c
// 0x1ce074d08
// 0x1ce1be97c
// 0x1ce1b4094
// 0x1ce1b4620
// 0x1cdf3fa4c
// 0x1cdf3f7f4
// 0x1cdeacd2c
// 0x1cdf40404
// 0x1ce1ba3cc
// 0x1ce1b9bec
#if MCUI_NEEDS_MCUI && MCUI_NEEDS_NPVM
// 0x1ce1c2780
@MainActor func fn_1ce1c2780<C: MCUI.NowPlayingController>(_ controller: MCUI.NowPlayingViewController<C>) {
    fn_1ce1bc668(controller.nowPlayingController.viewModel, true)
}
// 0x1ce1bc668
@MainActor func fn_1ce1bc668(_ viewModel: MCUI.NPVM.NowPlayingViewModel, _ fullScreen: Bool) {
    viewModel.presentation.playerStyle = fullScreen ? .fullScreen : .mini
}
#endif

extension MCUI {
    // 0x1e7906e40, 0x1e7906e38, 0x1ce1c15b0, 0x1e79267a0
    static let global_1e7906e40 = OSSignposter(logger: MCUI.nowPlayingLogger)

    // 0x1e7906dd0, 0x1e7906dc8, 0x1ce1e4b7c
    static let global_1e7906dd0 = Logger(subsystem: "com.apple.amp.MediaCoreUI", category: "CALayerSnapshot")

    // 0x1ce24ac98, 0x1ce1869c4
    struct SingleFireSignpost {
        let signposter: OSSignposter
        let name: StaticString
        var id: OSSignpostID
        var state: OSSignpostIntervalState?

        // 0x1ce186b0c
        mutating func begin(_ message: (any CustomStringConvertible)?) {
            guard state == nil else { return }                                                   // 0x1ce186bc4
            guard id != .null else { return }                                                    // 0x1ce186bd4, 0x1ce186bf0, 0x1ce186c14
            if let message {                                                                     // 0x1ce186c2c
                state = signposter.beginInterval(name, id: id, "\(message.description)")         // 0x1ce186d34, 0x1ce186d94, 0x1ce186e90
            } else {
                state = signposter.beginInterval(name, id: id)                                   // 0x1ce186e3c, 0x1ce186e90
            }
        }

        // 0x1ce186ee0
        mutating func end() {
            guard let state else { return }                                                      // 0x1ce18702c
            guard id != .null else { return }                                                    // 0x1ce187048, 0x1ce187068, 0x1ce187090
            signposter.endInterval(name, state)                                                  // 0x1ce187158, 0x1ce187204
            self.state = nil                                                                     // 0x1ce187238
            id = .null                                                                           // 0x1ce187240, 0x1ce187264
        }
    }
}

// 0x1ce24d9cc, 0x1ee6bbba0, 0x1ce1e5238
enum CALayerSnapshotError: Error {
    case bufferCreationFailed
    case cgImageBuilderFailed
    case emptySnapshot
    case missingContext
    case missingWindowScene
    case renderServerSnapshotFailed
    case retryAttemptsExceeded
}

extension CALayer {
    // 0x1ce1e1be4, 0x1ce1e1dac, 0x1ce1e2dd0, 0x1ce1e2ef0, 0x1ce1e3000
    @MainActor func snapshot(screen: UIScreen, preserveWideGamutColors: Bool) async throws -> UIImage {
        let logger = MCUI.global_1e7906dd0                                                       // 0x1ce1e1c8c
        CATransaction.commit()                                                                   // 0x1ce1e1dfc
        let windowScenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }   // 0x1ce1e1e1c, 0x1ce1e1e5c, 0x1ce1e1e70, 0x1ce1e166c
        guard let windowScene = windowScenes.first(where: { $0.screen == screen }) ?? windowScenes.first else {   // 0x1ce1e1e90, 0x1ce1e1ee4, 0x1ce1e1ef8, 0x1ce1e1f30
            logger.error("No window scene, couldn't snapshot layer \(self)")                    // 0x1ce1e2c0c, 0x1ce1e2c20
            throw CALayerSnapshotError.missingWindowScene                                       // 0x1ce1e2cbc
        }
        CATransaction.begin()                                                                    // 0x1ce1e1f5c
        let bounds = self.bounds                                                                 // 0x1ce1e1f64
        let view = UIView(frame: bounds)                                                         // 0x1ce1e1f94
        view.layer.addSublayer(self)                                                             // 0x1ce1e1fb4
        let window = UIWindow(windowScene: windowScene)                                          // 0x1ce1e1fcc
        window.windowLevel = UIWindow.Level(rawValue: -1000)                                     // 0x1ce1e1fe4
        window.addSubview(view)                                                                  // 0x1ce1e1ff4
        window.alpha = 0                                                                         // 0x1ce1e2000
        window.isHidden = false                                                                  // 0x1ce1e200c
        CATransaction.commit()                                                                   // 0x1ce1e2018
        let scale = screen.scale                                                                 // 0x1ce1e2020
        position = CGPoint(x: scale * position.x, y: scale * position.y)                         // 0x1ce1e202c, 0x1ce1e2038, 0x1ce1e2048
        let width = scale * self.bounds.width                                                    // 0x1ce1e2054
        let height = scale * self.bounds.height                                                  // 0x1ce1e2064
        var renderingOptions: [String: Any] = [kUIRenderingDestinationGamut: screen.gamut]      // 0x1e0160e28, 0x1ce1e20bc, 0x1ce1e20d4
        if preserveWideGamutColors {                                                             // 0x1ce1e20fc
            renderingOptions[kUIRenderingDestinationBufferFormat] = NSNumber(value: kCVPixelFormatType_64RGBAHalf)   // 0x1e0160e20, 0x1ce1e2134, 0x1ce1e2184
        }
        guard let buffer = _UIRenderingBufferCreate(renderingOptions, width, height) else {     // 0x1ce1e21a4, 0x1ce1e21e4
            logger.error("Failed to create buffer, couldn't snapshot layer \(self)")             // 0x1ce1e2794, 0x1ce1e27a8
            throw CALayerSnapshotError.bufferCreationFailed                                      // 0x1ce1e29ec
        }
        guard let context = self.context else {                                                  // 0x1ce1e21fc
            logger.error("No layer context ID, couldn't snapshot layer \(self)")                 // 0x1ce1e28d4, 0x1ce1e28ec
            throw CALayerSnapshotError.missingContext                                            // 0x1ce1e2af0
        }
        let contextId = context.contextId                                                        // 0x1ce1e2214
        var options: [String: Any] = [
            kCASnapshotMode: kCASnapshotModeLayer,                                               // 0x1e0102fc8, 0x1e0102fe8
            kCASnapshotDisplayName: screen.displayConfiguration!.name,                           // 0x1e0102f88, 0x1ce1e2294, 0x1ce1e22d4
            kCASnapshotContextId: contextId,                                                     // 0x1e0102f60, 0x1ce1e2328
            kCASnapshotLayerId: UInt64(UInt(bitPattern: ObjectIdentifier(self))),               // 0x1e0102fc0, 0x1ce1e234c
            kCASnapshotDestination: buffer,                                                      // 0x1e0102f70, 0x1ce1e2370
            kCASnapshotTransform: CATransform3DMakeScale(scale, scale, 1),                       // 0x1e0103020, 0x1ce1e23a0
            kCASnapshotEnforceSecureMode: true,                                                  // 0x1e0102f98, 0x1ce1e240c
        ]                                                                                        // 0x1ce1e2414
        if preserveWideGamutColors {                                                             // 0x1ce1e2454
            options[kCASnapshotWantsHDR] = true                                                  // 0x1e0103028, 0x1ce1e2488
        }
        let captured = MCUI.Unchecked(value: (layer: self, options: options, buffer: buffer))
        return try await withCheckedThrowingContinuation { continuation in                       // 0x1ce1e2504, 0x1ce1e2560
            Task.detached {                                                                      // 0x1ce1e2a3c, 0x1ce21a698, 0x1ce1e528c
                await fn_1ce1e379c(captured.value.layer, captured.value.options, preserveWideGamutColors, captured.value.buffer, continuation)
            }
        }
    }
}

// 0x1ce1e379c, 0x1ce1e3888
func fn_1ce1e379c(_ layer: CALayer, _ options: [String: Any], _ preserveWideGamutColors: Bool, _ buffer: IOSurfaceRef, _ continuation: CheckedContinuation<UIImage, any Error>) async {
    let logger = MCUI.global_1e7906dd0
    var attempt = 0                                                                              // 0x1ce1e38dc
    repeat {
        if attempt >= 1 {                                                                        // 0x1ce1e3938
            logger.error("Snapshot retry attempt: \(attempt), layer \(layer)")                    // 0x1ce1e3a20, 0x1ce1e3a2c
        }
        do {
            let image = try fn_1ce1e40f8(layer, options, preserveWideGamutColors, buffer)         // 0x1ce1e3acc
            logger.info("Snapshot succeeded, \(fn_1ce1e4abc(attempt))layer \(layer)")             // 0x1ce1e3da4, 0x1ce1e3de4, 0x1ce1e3df8
            continuation.resume(returning: image)                                                // 0x1ce1e3fd8
            return
        } catch {
            logger.error("Snapshot failed: \(error as NSError, privacy: .public), layer \(layer)")   // 0x1ce1e3b94, 0x1ce1e3bcc, 0x1ce1e3bd8
        }
        attempt += 1                                                                             // 0x1ce1e3c88
    } while attempt < 5                                                                          // 0x1ce1e3c94
    logger.error("Snapshot retry attempts exceeded, layer \(layer)")                             // 0x1ce1e3f28, 0x1ce1e3f3c
    continuation.resume(throwing: CALayerSnapshotError.retryAttemptsExceeded)                    // 0x1ce1e4024, 0x1ce1e4048
}

// 0x1ce1e40f8
func fn_1ce1e40f8(_ layer: CALayer, _ options: [String: Any], _ preserveWideGamutColors: Bool, _ buffer: IOSurfaceRef) throws -> UIImage {
    let logger = MCUI.global_1e7906dd0
    logger.info("Taking snapshot of layer \(layer)")                                             // 0x1ce1e42cc, 0x1ce1e42e0
    guard CARenderServerSnapshot(0, options) else {                                              // 0x1ce1e43a4, 0x1ce1e43ec
        logger.error("CARenderServerSnapshot failed to create snapshot for layer \(layer)")      // 0x1ce1e45b0, 0x1ce1e45c4
        throw CALayerSnapshotError.renderServerSnapshotFailed                                    // 0x1ce1e478c
    }
    let cgImage: CGImage?
    if preserveWideGamutColors {                                                                 // 0x1ce1e4400
        cgImage = _UIRenderingBufferCreateCGImage(buffer, nil)                                   // 0x1ce1e440c
    } else {
        cgImage = (buffer as AnyObject as! IOSurface).cgImageBuilder()!.buildCGImage()           // 0x1ce1e4628, 0x1ce1e463c
    }
    guard let cgImage else {
        logger.error("Failed to create image for layer \(layer)")                                // 0x1ce1e46d0, 0x1ce1e46e4
        throw CALayerSnapshotError.cgImageBuilderFailed                                          // 0x1ce1e4818
    }
    if fn_1ce1e4900(cgImage) {                                                                   // 0x1ce1e4424
        logger.error("Got transparent background snapshot for layer \(layer)")                  // 0x1ce1e44b0, 0x1ce1e44c4
        throw CALayerSnapshotError.emptySnapshot                                                 // 0x1ce1e48c0
    }
    let headroom = _UIRenderingBufferGetHeadroom(buffer)                                         // 0x1ce1e4798
    var result = cgImage
    if preserveWideGamutColors, headroom <= 1, let converted = fn_1ce1e49f4(cgImage) {           // 0x1ce1e47a0, 0x1ce1e47ac, 0x1ce1e47b4
        result = converted
    }
    return UIImage(cgImage: result)                                                              // 0x1ce1e4864
}

// 0x1ce1e4900
func fn_1ce1e4900(_ image: CGImage) -> Bool {
    guard let context = CGContext(data: nil, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: 1) else { return false }   // 0x1ce1e491c, 0x1ce1e4938, 0x1ce1e5400
    context.draw(image, in: CGRect(x: CGFloat(-image.width + 1), y: CGFloat(-image.height + 1), width: CGFloat(image.width), height: CGFloat(image.height)))   // 0x1ce1e494c, 0x1ce1e4964, 0x1ce1e49a4
    guard let data = context.data else { return false }                                          // 0x1ce1e49ac
    return data.assumingMemoryBound(to: UInt8.self)[3] == 0                                      // 0x1ce1e49b4, 0x1ce1e49c0
}

// 0x1ce1e49f4
func fn_1ce1e49f4(_ image: CGImage) -> CGImage? {
    guard let space = CGColorSpace(name: CGColorSpace.displayP3) else { return nil }             // 0x1e00e7190, 0x1ce1e4a14
    guard let context = CGContext(data: nil, width: image.width, height: image.height, bitsPerComponent: 8, bytesPerRow: 0, space: space, bitmapInfo: 5) else { return nil }   // 0x1ce1e4a48, 0x1ce1e5400
    context.draw(image, in: CGRect(x: 0, y: 0, width: CGFloat(image.width), height: CGFloat(image.height)))   // 0x1ce1e4a84
    return context.makeImage()                                                                   // 0x1ce1e4a8c
}

// 0x1ce1e4abc
func fn_1ce1e4abc(_ attempt: Int) -> String {
    if attempt < 1 { return "" }                                                                 // 0x1ce1e4ac0
    return "retry count: \(attempt), "                                                           // 0x1ce1e4af8, 0x1ce1e4b34, 0x1ce1e4b58
}

// 0x1ce09d178, 0x1ce09d220, 0x1ce09d40c
@MainActor func fn_1ce09d178(_ image: UIImage, _ rect: CGRect, _ screen: UIScreen) async -> UIImage? {
    let layer = CALayer()                                                                        // 0x1ce09d270
    layer.bounds = rect                                                                          // 0x1ce09d28c
    layer.isOpaque = true                                                                        // 0x1ce09d298
    layer.anchorPoint = .zero                                                                    // 0x1ce09d2a8
    layer.drawsAsynchronously = true                                                             // 0x1ce09d2b4
    let mirrorLayer = NowPlayingArtworkMirrorReplicatorLayer()                                   // 0x1ce09d2bc, 0x1ce1d7058
    fn_1ce1d6af8(mirrorLayer, image)                                                             // 0x1ce09d2dc
    mirrorLayer.isOpaque = true                                                                  // 0x1ce09d2ec
    mirrorLayer.bounds = layer.bounds                                                            // 0x1ce09d2f4, 0x1ce09d2fc
    mirrorLayer.anchorPoint = .zero                                                              // 0x1ce09d30c
    mirrorLayer.drawsAsynchronously = true                                                       // 0x1ce09d318
    layer.addSublayer(mirrorLayer)                                                               // 0x1ce09d328
    let effectLayer = EffectLayer()                                                              // 0x1ce09d32c, 0x1ce09ce48
    effectLayer.bounds = layer.bounds                                                            // 0x1ce09d344, 0x1ce09d34c
    effectLayer.anchorPoint = .zero                                                              // 0x1ce09d35c
    effectLayer.drawsAsynchronously = true                                                       // 0x1ce09d368
    layer.addSublayer(effectLayer)                                                               // 0x1ce09d374
    return try? await layer.snapshot(screen: screen, preserveWideGamutColors: true)              // 0x1ce09d408, 0x1ce09d4f4, 0x1ce09d6a0
}

// 0x1cdfbe794, 0x1cdfbe8fc, 0x1cdfbed14
@MainActor func fn_1cdfbe794(_ inputs: MCUI.NPVM.BackgroundArtworkSnapshotInputs, _ window: UIWindow) async -> UIImage? {
    guard let screen = window.windowScene?.screen else { return nil }                            // 0x1cdfbe938, 0x1cdfbe94c, 0x1cdfbecb4
    let layoutDirection: LayoutDirection = window.effectiveUserInterfaceLayoutDirection == .leftToRight ? .leftToRight : .rightToLeft   // 0x1cdfbe984, 0x1cdfbe9a0, 0x1cdfbe9b8
    let geometry = inputs.viewGeometry
    let layout = fn_1ce1940ac_Layout(
        size: geometry.size,
        field16: geometry.displayScale,
        field24: geometry.safeAreaInsets.top,
        field32: geometry.safeAreaInsets.leading,
        field40: geometry.safeAreaInsets.bottom,
        field48: geometry.safeAreaInsets.trailing,
        field56: geometry.layoutMargins.top,
        field64: geometry.layoutMargins.leading,
        field72: geometry.layoutMargins.bottom,
        field80: geometry.layoutMargins.trailing
    )                                                                                            // 0x1cdfbe9bc..0x1cdfbe9e0
    let payload: CGFloat
    let tag: UInt8
    switch inputs.variant {                                                                      // 0x1cdfbe9e4, 0x1cdfbe9e8
    case .regular(let metadataTopY):
        payload = metadataTopY
        tag = 0
    case .regularExtendedWithHostedContent(let metadataTopY):
        payload = metadataTopY
        tag = 1
    case .compact:
        payload = CGFloat(Double(bitPattern: 0))
        tag = 2
    case .compactLandscape:
        payload = CGFloat(Double(bitPattern: 1))
        tag = 2
    }
    let configuration = fn_1ce1940ac(layout, payload, tag, layoutDirection)                      // 0x1cdfbea00
    CATransaction.begin()                                                                        // 0x1cdfbea14
    CATransaction.setDisableActions(true)                                                        // 0x1cdfbea20
    let layer = CALayer()                                                                        // 0x1cdfbea30
    layer.bounds = window.bounds                                                                 // 0x1cdfbea40, 0x1cdfbea48
    layer.isOpaque = true                                                                        // 0x1cdfbea54
    layer.anchorPoint = .zero                                                                    // 0x1cdfbea64
    layer.drawsAsynchronously = true                                                             // 0x1cdfbea70
    let backgroundLayer = NowPlayingCustomArtworkBackgroundLayer()                               // 0x1cdfbea78, 0x1ce1c6280
    let artworkLayer = CALayer()                                                                 // 0x1cdfbea94
    artworkLayer.contents = inputs.image.cgImage                                                 // 0x1cdfbeaa4, 0x1cdfbeabc
    backgroundLayer.artworkLayer = artworkLayer                                                  // 0x1cdfbeaec, 0x1ce1c5ab4
    backgroundLayer.effectConfiguration = configuration.effectConfiguration                      // 0x1cdfbeb40, 0x1cdfbf0f4
    backgroundLayer.layoutRegion = configuration.layoutRegion                                    // 0x1cdfbeb5c
    backgroundLayer.fn_1ce1c5c80(nil)                                                            // 0x1cdfbeb64
    backgroundLayer.isOpaque = true                                                             // 0x1cdfbeb74
    backgroundLayer.bounds = layer.bounds                                                        // 0x1cdfbeb7c, 0x1cdfbeb84
    backgroundLayer.anchorPoint = .zero                                                          // 0x1cdfbeb94
    backgroundLayer.drawsAsynchronously = true                                                   // 0x1cdfbeba0
    layer.addSublayer(backgroundLayer)                                                           // 0x1cdfbebb0
    if configuration.flag {                                                                      // 0x1cdfbebb4, 0x1cdfbebc4
        let effectLayer = EffectLayer()                                                          // 0x1cdfbebcc, 0x1ce09ce48
        effectLayer.bounds = layer.bounds                                                        // 0x1cdfbebe0, 0x1cdfbebe8
        effectLayer.anchorPoint = .zero                                                          // 0x1cdfbebf8
        effectLayer.drawsAsynchronously = true                                                   // 0x1cdfbec04
        layer.addSublayer(effectLayer)                                                           // 0x1cdfbec10
    }
    CATransaction.commit()                                                                       // 0x1cdfbec20
    return try? await layer.snapshot(screen: screen, preserveWideGamutColors: true)              // 0x1cdfbecb0, 0x1cdfbedfc, 0x1cdfbeff0
}
