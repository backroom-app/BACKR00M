import SwiftUI
import UIKit

@MainActor @Observable
final class BarCover {
    static let shared = BarCover()

    private(set) var covered = false
    @ObservationIgnored weak var tabs: UITabBarController?
    @ObservationIgnored private var holds = 0
    @ObservationIgnored private var settling = false
    @ObservationIgnored private var hidTabBar = false

    @MainActor final class Hold {
        private var cover: BarCover?

        fileprivate init(_ cover: BarCover) {
            self.cover = cover
        }

        func release() {
            cover?.letGo()
            cover = nil
        }
    }

    static func hold() -> Hold {
        shared.hold()
    }

    func hold() -> Hold {
        holds += 1
        settleSoon()
        return Hold(self)
    }

    fileprivate func letGo() {
        holds = max(0, holds - 1)
        settleSoon()
    }

    private func settleSoon() {
        guard !settling else { return }
        settling = true
        Task { @MainActor in self.settle() }
    }

    private func settle() {
        settling = false
        let now = holds > 0
        if covered != now { covered = now }
        tabBar(hidden: now && !AppRouter.shared.isPopupOpen)
    }

    private func tabBar(hidden: Bool) {
        guard let tabs else { return }
        if hidden, !hidTabBar, !tabs.isTabBarHidden, !tabs.tabBar.isHidden {
            hidTabBar = true
            tabs.setTabBarHidden(true, animated: true)
        } else if !hidden, hidTabBar {
            hidTabBar = false
            tabs.setTabBarHidden(false, animated: true)
        }
    }
}

extension View {
    func coversBars() -> some View {
        modifier(CoversBars())
    }
}

private struct CoversBars: ViewModifier {
    @State private var hold: BarCover.Hold?

    func body(content: Content) -> some View {
        content
            .onAppear {
                if hold == nil { hold = BarCover.shared.hold() }
            }
            .onDisappear {
                hold?.release()
                hold = nil
            }
    }
}
