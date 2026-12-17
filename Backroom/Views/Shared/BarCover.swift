import SwiftUI
import UIKit

@MainActor @Observable
final class BarCover {
    static let shared = BarCover()
    static let fade: TimeInterval = 0.2

    private(set) var covered = false
    @ObservationIgnored weak var tabs: UITabBarController?
    @ObservationIgnored private var holds = 0
    @ObservationIgnored private var settling = false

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
        bars(faded: now && !AppRouter.shared.isPopupOpen)
    }

    private func bars(faded: Bool) {
        guard let tabs else { return }
        let shown: CGFloat = faded ? 0 : 1
        let bar = tabs.popupBar
        guard bar.alpha != shown || tabs.tabBar.alpha != shown else { return }
        UIView.animate(withDuration: BarCover.fade) {
            bar.alpha = shown
            tabs.tabBar.alpha = shown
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
