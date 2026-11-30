enum HomePage: Equatable {
    case library, social, inbox, settings

    #if DEBUG
    static let shown: [HomePage] = [.library, .social, .inbox, .settings]
    #else
    static let shown: [HomePage] = [.library, .settings]
    #endif

    var title: String {
        switch self {
        case .library: "Library"
        case .social: "Social"
        case .inbox: "Inbox"
        case .settings: "Settings"
        }
    }

    static func floatingPill(on page: HomePage) -> Double {
        page == .settings ? 1 : 0
    }
}
