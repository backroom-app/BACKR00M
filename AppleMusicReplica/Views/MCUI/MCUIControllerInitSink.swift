#if MCUI_NEEDS_NPVM
import Combine
extension MCUI.NowPlayingViewController {
    // 0x1ce1b4f9c
    func fn_1ce1b4f9c(_ value: UInt8) {
        let playerStyle = nowPlayingController.viewModel.presentation.playerStyle
        if value > 0xfd { return }
        if value & 0x80 == 0 {
            if playerStyle == .fullScreen { return }
            fn_1ce1b61e8(value & 1 == 1)
        } else {
            if playerStyle == .mini { return }
            fn_1ce1b8270(value & 1 == 1)
        }
    }

    // 0x1ce1b61e8
    func fn_1ce1b61e8(_ flag: Bool) {
        guard let parts = fn_1ce1b61e8_p1(flag) else { return }
        fn_1ce1b61e8_p2(parts.backdrop, parts.window, flag)
    }

    // 0x1ce1b61e8
    func fn_1ce1b61e8_p1(_ flag: Bool) -> (backdrop: BackdropView?, window: UIWindow?)? {
        // 0x1ce1b62c8
        if expandedVC!.isBeingPresented { return nil }
        // 0x1ce1b62e0
        if expandedVC!.isBeingDismissed { return nil }
        // 0x1ce1b62f4
        let lifecycle = nowPlayingController.viewModel.lifecycle
        // 0x1ce1b63a4
        guard lifecycle.transitionPhase != .expanding else { return nil }
        // 0x1ce1b63a8
        if hostingViewController!.presentedViewController != nil { return nil }
        // 0x1ce1b63e8
        MCUI.nowPlayingLogger.log("NowPlayingViewController expanding")
        // 0x1ce1b64c0
        if let delegate {
            var a = false
            var b = true
            // 0x1ce1b64fc
            unread_1ce1b64fc(delegate, &a, &b, flag)
        }
        // 0x1ce1b6520
        if let backdrop = backdropView {
            // 0x1ce18ac94
            backdrop.fn_1ce18ac94()
        }
        // 0x1ce1b654c
        contextMenuInteraction?.dismissMenu()
        // 0x1ce1b655c
        expandedVC!.modalPresentationStyle = .formSheet
        // 0x1ce1b6570
        expandedVC!.transitioningDelegate = self
        // 0x1ce1b6584
        guard let sheet = expandedVC!.sheetPresentationController else { return nil }
        // 0x1ce1b6598
        sheet.delegate = self
        // 0x1ce1b65a0
        sheet._setWantsFullScreen(true)
        // 0x1ce1b65b0
        sheet._setAllowsInteractiveDismissWhenFullScreen(false)
        // 0x1ce1b65c0
        sheet._setShouldDismissWhenTappedOutside(true)
        // 0x1ce1b65dc
        if let presentedSheet = expandedVC!.sheetPresentationController {
            // 0x1ce1b6678
            presentedSheet._setCornerRadiusForPresentationAndDismissal(expandedVC!.windowProperties.miniPlayerContainerSize.height * 0.5)
        }
        // 0x1ce1b668c
        let windowProperties = expandedVC!.windowProperties
        // 0x1ce1b66b0
        let grabberTopSpacing = sheet._grabberTopSpacing
        // 0x1ce1b66b8
        if windowProperties.grabberTopPadding != grabberTopSpacing {
            windowProperties.grabberTopPadding = grabberTopSpacing
        }
        // 0x1ce1b6770
        if isMiniPlayerInstalled {
            // 0x1ce1b6780
            let expanded = expandedVC!
            // 0x1ce1b678c
            let collapsed = collapsedVC!
            // 0x1ce1b67bc
            let style = collapsed.miniPlayerContainer.traitCollection.userInterfaceStyle
            // 0x1ce1b67e8
            unread_1ce1b67e8(expanded, style, 0)
        }
        // 0x1ce1b67f4
        guard let backdrop = backdropView else { return (backdrop: nil, window: nil) }
        // 0x1ce1b6824
        let window = view.window
        // 0x1ce1b6834
        return (backdrop: backdrop, window: window)
    }

    // 0x1ce1b6838
    func fn_1ce1b61e8_p2(_ backdrop: BackdropView?, _ window: UIWindow?, _ flag: Bool) {
        if let backdrop {
            if let window {
                let bounds = window.bounds
                backdrop.fn_1ce18b034(bounds.width, bounds.height, false)
            } else {
                backdrop.fn_1ce18b034(0, 0, true)
            }
        }
        // 0x1ce1b6874
        let lifecycle = nowPlayingController.viewModel.lifecycle
        // 0x1ce1b6894
        if lifecycle.transitionPhase == .expanding {
            // 0x1ce1b6904
            lifecycle.fn_1ce18f6c8(.expanding)
        } else {
            lifecycle.transitionPhase = .expanding
        }
        // 0x1ce1b6914
        let presenter = hostingViewController!
        // 0x1ce1b6924
        let expanded = expandedVC!
        // 0x1ce1b6938
        presenter.present(expanded, animated: flag, completion: { self.unread_1ce1c2a6c(flag) })
    }

    // UNREAD 0x1ce1c2a6c
    func unread_1ce1c2a6c(_ flag: Bool) {
        fatalError("UNREAD 0x1ce1c2a6c")
    }

    // UNREAD 0x1ce1b64fc
    func unread_1ce1b64fc(_ delegate: any NowPlayingViewControllerDelegate, _ a: inout Bool, _ b: inout Bool, _ flag: Bool) {
        fatalError("UNREAD 0x1ce1b64fc")
    }

    // UNREAD 0x1ce1b67e8
    func unread_1ce1b67e8(_ expanded: ExpandedViewController, _ style: UIUserInterfaceStyle, _ mode: UInt8) {
        fatalError("UNREAD 0x1ce1b67e8")
    }

    // 0x1ce1b6a6c
    func fn_1ce1b6a6c(_ style: UIUserInterfaceStyle, _ mode: UInt8) {
        // 0x1ce1b6bb0
        if mode == 0 {
            // 0x1ce1b6c2c
            if let sheet = sheetPresentationController { sheet._setNonLargeBackground(UIColor.clear) }
            // 0x1ce1b6c7c
            if let sheet = sheetPresentationController { sheet._setLargeBackground(UIColor.clear) }
            // 0x1ce1b6cc0
            let hostView = fn_1ce1bf778()
            // 0x1ce1b6cd0
            _ = UIKit._Glass._Variant.regular
            // 0x1ce1b6ce0
            let variant = UIKit._Glass._Variant.adaptive(style: style)
            // 0x1ce1b6d08
            let glass = UIKit._Glass(variant, smoothness: 6.0)
            // 0x1ce1b6d30
            hostView._background = glass.flexible(true)
            // 0x1ce1b6d6c
            f_0xe10?.frame = view.bounds
            // 0x1ce1b6dd4
            view.insertSubview(f_0xe10!, at: 0)
            return
        }
        // 0x1ce1b6bc0
        if mode == 1 {
            // 0x1ce1b6bc4
            fn_1ce1bf7f0().setAdaptiveStyle(style)
            if let sheet = sheetPresentationController { sheet._setLargeBackground(f_0xe08) }
            // 0x1ce1b6c04
            if let sheet = sheetPresentationController { sheet._setNonLargeBackground(f_0xe08) }
            // 0x1ce1b6e3c
            return
        }
        // 0x1ce1b6de8
        fn_1ce1bf778().removeFromSuperview()
        if let sheet = sheetPresentationController { sheet._setNonLargeBackground(nil) }
        if let sheet = sheetPresentationController { sheet._setLargeBackground(nil) }
    }

    // 0x1ce1bf778
    func fn_1ce1bf778() -> UIView {
        if let view = f_0xe10 { return view }
        let view = UIView()
        view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        f_0xe10 = view
        return view
    }

    // 0x1ce1b6ea8
    func fn_1ce1b6ea8(_ flag: Bool) {
        // 0x1ce1b6f30
        let lifecycle = nowPlayingController.viewModel.lifecycle
        // 0x1ce1b6fa4
        if lifecycle.transitionPhase == .expanded {
            // 0x1ce1b6fa8
            lifecycle.fn_1ce18f6c8(.expanded)
        } else {
            // 0x1ce1b6fbc
            lifecycle.withMutation(keyPath: \.transitionPhase) { lifecycle.fn_1ce18f6c8(.expanded) }
        }
        // 0x1ce1b7084
        let expanded = expandedVC!
        // 0x1ce1b708c
        unread_1ce1bf778(expanded).removeFromSuperview()
        // 0x1ce1b709c
        if let sheet = expanded.sheetPresentationController { sheet._setNonLargeBackground(nil) }
        // 0x1ce1b70c0
        if let sheet = expanded.sheetPresentationController { sheet._setLargeBackground(nil) }
        // 0x1ce1b70e8
        let expandedAgain = expandedVC!
        // 0x1ce1b70f8
        if let sheet = expandedAgain.sheetPresentationController { sheet._setAllowsInteractiveDismissWhenFullScreen(true) }
        // 0x1ce1b711c
        let viewModel = nowPlayingController.viewModel
        // 0x1ce1b7140
        viewModel.miniPlayerNotice.fn_1ce157a74(false)
        // 0x1ce1b7148
        tabBarSnapshot?.removeFromSuperview()
        // 0x1ce1b7158
        miniPlayerSnapshotView?.removeFromSuperview()
        // 0x1ce1b7168
        miniPlayerSnapshotView = nil
        // 0x1ce1b7178
        if !flag {
            // 0x1ce1b717c
            fn_1ce1b717c()
        }
        // 0x1ce1b71d0
        MCUI.fn_1ce1b9b08(self)
        // 0x1ce1b71d8
        if let delegate = delegate {
            // 0x1ce1b7200
            var a = false
            // 0x1ce1b7208
            var b = true
            // 0x1ce1b7214
            unread_1ce1b721c(delegate, &a, &b, flag)
        }
        // 0x1ce1b7238
        unread_1ce1b7238(flag)
    }

    // 0x1ce1bf7f0
    func fn_1ce1bf7f0() -> _UIViewGlass {
        if let glass = f_0xe08 { return glass }
        let glass = _UIViewGlass(variant: 0, smoothness: 6)
        glass.setFlexible(true)
        f_0xe08 = glass
        return glass
    }

    // UNREAD 0x1ce1bf778
    func unread_1ce1bf778(_ expanded: ExpandedViewController) -> UIView {
        fatalError("UNREAD 0x1ce1bf778")
    }

    // 0x1cdf35360
    func fn_1cdf35360(_ presentation: MCUI.NPVM.Presentation, _ value: MCUI.NPVM.PlayerStyle) {
        if unread_1cdf35360_storedStyle(presentation) == value {
            fn_1cdf35020(presentation, value)
            unread_1cdf35360_storeStyle(presentation, value)
            presentation.playerStyleSubject.send(presentation.playerStyle)
        } else {
            unread_1cdf35360_withMutation(presentation, value)
        }
    }

    // UNREAD 0x1cdf35360
    func unread_1cdf35360_storedStyle(_ presentation: MCUI.NPVM.Presentation) -> MCUI.NPVM.PlayerStyle {
        fatalError("UNREAD 0x1cdf35360")
    }

    // UNREAD 0x1cdf35360
    func unread_1cdf35360_storeStyle(_ presentation: MCUI.NPVM.Presentation, _ value: MCUI.NPVM.PlayerStyle) {
        fatalError("UNREAD 0x1cdf35360")
    }

    // UNREAD 0x1cdf35360
    func unread_1cdf35360_withMutation(_ presentation: MCUI.NPVM.Presentation, _ value: MCUI.NPVM.PlayerStyle) {
        fatalError("UNREAD 0x1cdf35360")
    }

    // 0x1cdf35020
    func fn_1cdf35020(_ presentation: MCUI.NPVM.Presentation, _ value: MCUI.NPVM.PlayerStyle) {
        MCUI.nowPlayingLogger.log(level: .default, "Will update player style from \(String(describing: presentation.playerStyle)) to \(String(describing: value))")
    }

    // 0x1cdf35470
    func fn_1cdf35470(_ presentation: MCUI.NPVM.Presentation, _ value: MCUI.NPVM.PlayerStyle) {
        fn_1cdf35020(presentation, value)
        presentation.fn_1cdf35470_store(value)
        presentation.playerStyleSubject.send(presentation.playerStyle)
    }

    // 0x1ce1b717c
    func fn_1ce1b717c() {
        // 0x1ce1b717c
        let viewModelAgain = nowPlayingController.viewModel
        // 0x1ce1b71a8
        fn_1cdf35360(viewModelAgain.presentation, .fullScreen)
        // 0x1ce1b71b0
        let backdrop = backdropView!
        // 0x1ce1b71c8
        backdrop.fn_1ce18b308()
    }

    // 0x1ce1b9b08
    func fn_1ce1b9b08() {
        let lifecycle = nowPlayingController.viewModel.lifecycle
        let expanded = lifecycle.transitionPhase == .expanded
        let host = uiHostingController!
        let contrast = host.traitCollection.accessibilityContrast
        let dark = expanded && contrast != .high
        let highContrast = contrast == .high
        MCUI.nowPlayingLogger.log(level: .default, "NowPlayingViewController setting system glass to dark=\(dark) because expanded=\(expanded) and highContrast=\(highContrast)")
        var overrides = host.traitOverrides
        if dark {
            overrides.userInterfaceStyle = .dark
        } else {
            overrides.remove(UITraitUserInterfaceStyle.self)
        }
        host.traitOverrides = overrides
    }

    // UNREAD 0x1ce1b721c
    func unread_1ce1b721c(_ delegate: any NowPlayingViewControllerDelegate, _ a: inout Bool, _ b: inout Bool, _ flag: Bool) {
        fatalError("UNREAD 0x1ce1b721c")
    }

    // UNREAD 0x1ce1b7238
    func unread_1ce1b7238(_ flag: Bool) {
        fatalError("UNREAD 0x1ce1b7238")
    }

    // 0x1ce1b8270
    func fn_1ce1b8270(_ flag: Bool) {
        if (f_0x888 as! UIViewController).isBeingPresented { return }
        if (f_0x888 as! UIViewController).isBeingDismissed { return }
        let subject: CurrentValueSubject<Bool, Never> = unread_1cdee4964(self)
        if subject.value {
            MCUI.nowPlayingLogger.log(level: .default, "NowPlayingViewController received request to collapse while video is fullscreen. Holding collapse until video exits full")
            let controller = f_0xa88_weak
            let cancellable = subject.filter { !$0 }.first().receive(on: DispatchQueue.main, options: nil).sink { _ in fn_1ce1c2918(controller, flag) }
            f_0x7b8 = cancellable
        } else {
            MCUI.nowPlayingLogger.log(level: .default, "NowPlayingViewController triggering collapse")
            unread_1ce1b8a20()
            (f_0xa88_weak as! UIViewController).dismiss(animated: flag, completion: nil)
        }
    }

    // 0x1ce1c2918
    func fn_1ce1c2918(_ controller: AnyObject?, _ flag: Bool) {
        fn_1ce1b8c38(controller, flag)
    }

    // 0x1ce1b8c38
    func fn_1ce1b8c38(_ controller: AnyObject?, _ flag: Bool) {
        // 0x1d013cc00
        // 0x1cdeb13fc
        MCUI.nowPlayingLogger.log(level: .default, "NowPlayingViewController continuing collapse after video exited fullscreen.")
        if let controller {
            (controller as! UIViewController).dismiss(animated: flag, completion: nil)
        }
    }

    // UNREAD 0x1ce1b8a20
    func unread_1ce1b8a20() {
        fatalError("UNREAD 0x1ce1b8a20")
    }
}
#endif
