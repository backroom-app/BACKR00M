enum HomePage: Equatable {
    case library, social, settings

    #if DEBUG
    static let shown: [HomePage] = [.library, .social, .settings]
    #else
    static let shown: [HomePage] = [.library, .settings]
    #endif

    var title: String {
        switch self {
        case .library: "Library"
        case .social: "Social"
        case .settings: "Settings"
        }
    }

    static func floatingCircle(on page: HomePage) -> (symbol: String, label: String) {
        page == .social ? ("bell", "Notifications") : (FavoriteSymbol.state(true), "Favorites")
    }

    static func floatingPill(on page: HomePage) -> Double {
        page == .settings ? 1 : 0
    }
}
