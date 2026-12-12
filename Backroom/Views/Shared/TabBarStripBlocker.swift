import SwiftUI
import UIKit

struct TabBarControllerProbe: UIViewRepresentable {
    let found: @MainActor (UITabBarController) -> Void

    func makeUIView(context: Context) -> ProbeView {
        let view = ProbeView()
        view.isUserInteractionEnabled = false
        view.found = found
        return view
    }

    func updateUIView(_ uiView: ProbeView, context: Context) {}

    final class ProbeView: UIView {
        var found: (@MainActor (UITabBarController) -> Void)?

        private var hasReported = false

        override func didMoveToWindow() {
            super.didMoveToWindow()
            reportTabBarController()
        }

        override func layoutSubviews() {
            super.layoutSubviews()
            reportTabBarController()
        }

        private func reportTabBarController() {
            guard !hasReported, let root = window?.rootViewController, let tabs = Self.tabBarController(in: root) else { return }
            hasReported = true
            let callback = found
            MainActor.assumeIsolated { callback?(tabs) }
        }

        private static func tabBarController(in controller: UIViewController) -> UITabBarController? {
            if let tabs = controller as? UITabBarController { return tabs }
            for child in controller.children {
                if let tabs = tabBarController(in: child) { return tabs }
            }
            if let presented = controller.presentedViewController { return tabBarController(in: presented) }
            return nil
        }
    }
}

final class TabBarStripBlockerView: UIView {
    weak var tabBar: UITabBar?

    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        guard let tabBar, tabBar.window != nil, !tabBar.isHidden, tabBar.alpha > 0.01 else { return false }
        let top = tabBar.convert(tabBar.bounds, to: self).minY
        return point.y >= top && point.y <= bounds.height
    }
}

struct TabBarStripBlocker: ViewModifier {
    func body(content: Content) -> some View {
        content.background(TabBarControllerProbe { tabs in
            Self.install(on: tabs)
        })
    }

    @MainActor private static func install(on tabs: UITabBarController) {
        let tabBar = tabs.tabBar
        MiniBarFrame.shared.tabBar = tabBar
        guard let parent = tabBar.superview else { return }
        if parent.subviews.contains(where: { $0 is TabBarStripBlockerView }) { return }
        let blocker = TabBarStripBlockerView(frame: parent.bounds)
        blocker.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        blocker.backgroundColor = .clear
        blocker.tabBar = tabBar
        parent.insertSubview(blocker, belowSubview: tabBar)
    }
}
