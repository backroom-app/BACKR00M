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

    struct BottomButtons: Equatable {
        private var height: CGFloat?

        init() {}

        var footer: Footer { Footer.of(height) }

        mutating func measured(_ height: CGFloat) { self.height = height }
    }

    enum Footer: Equatable {
        case none
        case pending
        case measured(CGFloat)

        var height: CGFloat {
            if case .measured(let height) = self { return height }
            return 0
        }

        static func of(_ measured: CGFloat?) -> Footer {
            measured.map(Footer.measured) ?? .pending
        }

        static func combined(_ a: Footer, _ b: Footer) -> Footer {
            switch (a, b) {
            case (.pending, _), (_, .pending): .pending
            case (.none, _): b
            case (_, .none): a
            case (.measured(let one), .measured(let other)): .measured(max(one, other))
            }
        }
    }

    static func listNeed(content: CGSize, insetTop: CGFloat, container: CGSize) -> CGFloat? {
        guard content.height > 0, content.width <= container.width + 1 else { return nil }
        return content.height + insetTop
    }

    static func heights(after old: Heights, need: CGFloat?, list: Bool, screen: Screen) -> Heights {
        guard let need, need > 0, screen.full > 0 else { return old }
        if need > screen.full + 1 { return .grows }
        if list, need > screen.medium + 1 { return .grows }
        if case .fits(let shown) = old, abs(shown - need) < 1 { return old }
        return .fits(min(need.rounded(.up), screen.full))
    }

    static func opening(remembered: Heights?) -> Heights {
        remembered ?? .measuring
    }

    struct Fitter: Equatable {
        private(set) var heights = Heights.measuring
        private var own: CGFloat = 0
        private var room: CGFloat = 0
        private var list: CGFloat?
        private var footer = Footer.none
        private var fillsRoom = false
        private var shownBefore: [CGFloat] = []

        init(starting: Heights = .measuring) {
            heights = starting
        }

        mutating func footer(_ footer: Footer, screen: Screen) { self.footer = footer; refit(screen) }
        mutating func own(_ height: CGFloat, screen: Screen) { own = height; refit(screen) }
        mutating func room(_ height: CGFloat, screen: Screen) { room = height; refit(screen) }
        mutating func list(_ need: CGFloat?, screen: Screen) {
            guard let need else { return }
            list = need
            refit(screen)
        }

        private mutating func refit(_ screen: Screen) {
            guard footer != .pending else { return }
            if list == nil, heights == .measuring, own > 0, room > 0, abs(own - room) <= 1 { fillsRoom = true }
            if list == nil, fillsRoom { return }
            let need = list.map { $0 + footer.height } ?? (own > 0 && room > 0 && abs(own - room) > 1 ? own : nil)
            let next = SheetFit.heights(after: heights, need: need, list: list != nil, screen: screen)
            if case .fits(let new) = next, case .fits(let now) = heights, new < now - 1,
               shownBefore.contains(where: { abs($0 - new) < 1 }) { return }
            if next != heights, case .fits(let now) = heights { shownBefore.append(now) }
            heights = next
        }
    }
}
