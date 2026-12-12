import Foundation

enum SheetFit {
    enum Heights: Equatable {
        case measuring
        case fits(CGFloat)
        case grows

        var showsDragBar: Bool { self == .grows }
    }

    struct Screen: Equatable {
        var full: CGFloat
        var medium: CGFloat
    }

    enum Footer: Equatable {
        case none
        case pending
        case measured(CGFloat)

        var height: CGFloat {
            if case .measured(let height) = self { return height }
            return 0
        }

        static func combined(_ a: Footer, _ b: Footer) -> Footer {
            .measured(a.height + b.height)
        }
    }

    static func listNeed(content: CGSize, insetTop: CGFloat, container: CGSize) -> CGFloat? {
        guard content.height > 0, content.width <= container.width + 1 else { return nil }
        return content.height + insetTop
    }

    static func heights(after old: Heights, need: CGFloat?, list: Bool = false, screen: Screen) -> Heights {
        guard let need, need > 0, screen.full > 0 else { return old }
        if need > screen.full + 1 { return .grows }
        if case .fits(let shown) = old, abs(shown - need) < 1 { return old }
        return .fits(min(need.rounded(.up), screen.full))
    }

    struct Fitter: Equatable {
        private(set) var heights = Heights.measuring
        private var own: CGFloat = 0
        private var room: CGFloat = 0
        private var list: CGFloat?
        private var footer = Footer.none

        mutating func footer(_ footer: Footer, screen: Screen) { self.footer = footer; refit(screen) }
        mutating func own(_ height: CGFloat, screen: Screen) { own = height; refit(screen) }
        mutating func room(_ height: CGFloat, screen: Screen) { room = height; refit(screen) }
        mutating func list(_ need: CGFloat?, screen: Screen) {
            guard let need else { return }
            list = need
            refit(screen)
        }

        private mutating func refit(_ screen: Screen) {
            if let list, screen.full > 0, list + footer.height > screen.full / 2 + 1 {
                heights = .grows
                return
            }
            let need = list.map { $0 + footer.height } ?? (own > 0 && room > 0 && abs(own - room) > 1 ? own : nil)
            heights = SheetFit.heights(after: heights, need: need, screen: screen)
        }
    }
}
