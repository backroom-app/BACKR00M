struct FloatingCircle: Equatable {
    var symbol: String
    var label: String
    var count = 0

    var countText: String? { Self.countText(count) }

    static func countText(_ count: Int) -> String? {
        guard count > 0 else { return nil }
        return count > 99 ? "99+" : "\(count)"
    }
}

struct FloatingCircleFade: Equatable {
    var from: HomePage
    var to: HomePage
    var share: Double
}

extension HomePage {
    static func floatingCircle(on page: HomePage, favorites: Int, unread: Int) -> FloatingCircle {
        guard page == .social else {
            return FloatingCircle(symbol: FavoriteSymbol.state(favorites > 0), label: "Favorites", count: favorites)
        }
        return FloatingCircle(symbol: unread > 0 ? "bell.fill" : "bell", label: "Notifications", count: unread)
    }

    static func floatingFade(on page: HomePage, toward neighbor: HomePage?, fraction: Double) -> FloatingCircleFade {
        let next = neighbor ?? page
        let from = floatingPill(on: page) == 1 ? next : page
        let to = floatingPill(on: next) == 1 ? from : next
        return FloatingCircleFade(from: from, to: to, share: from == to ? 0 : fraction)
    }
}
