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

    enum TopButton: Equatable {
        case finishEditing, settings, findFriends, profile

        var ownGlass: Bool { self != .profile }
    }

    #if DEBUG
    private static let socialTopButtons: [TopButton] = [.findFriends, .profile]
    #else
    private static let socialTopButtons: [TopButton] = []
    #endif

    static func topBarButtons(on page: HomePage, editingPins: Bool, scrolledAway: Bool, covered: Bool) -> [TopButton] {
        let buttons: [TopButton]
        switch page {
        case .library: buttons = editingPins ? [.finishEditing] : [.settings]
        case .social: buttons = socialTopButtons
        case .settings: buttons = []
        }
        let stays = buttons.contains(.finishEditing)
        return covered || (scrolledAway && !stays) ? [] : buttons
    }
}
