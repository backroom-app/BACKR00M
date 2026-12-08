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

    static func floatingPill(on page: HomePage) -> Double {
        page == .settings ? 1 : 0
    }

    static func toolbarPage(on page: Int, _ neighbor: Int?, fraction: Double) -> Int {
        guard let neighbor, fraction >= 0.5 else { return page }
        return neighbor
    }
}
