enum HomePage: Equatable {
    case library, social

    #if DEBUG
    static let shown: [HomePage] = [.library, .social]
    #else
    static let shown: [HomePage] = [.library]
    #endif

    var title: String {
        switch self {
        case .library: "Library"
        case .social: "Social"
        }
    }

    enum TopButton: Hashable {
        case finishEditing, favorites, settings, inbox, findFriends, profile

        var label: String {
            switch self {
            case .finishEditing: "Finish Editing"
            case .favorites: "Favorites"
            case .settings: "Settings"
            case .inbox: "Inbox"
            case .findFriends: "Find friends"
            case .profile: "Your profile"
            }
        }

        func symbol(favorites: Int) -> String? {
            switch self {
            case .favorites: FavoriteSymbol.state(favorites > 0)
            case .settings: "gearshape"
            case .findFriends: "magnifyingglass"
            case .finishEditing, .inbox, .profile: nil
            }
        }
    }

    static let topBarSlots = 3

    #if DEBUG
    private static let socialTopButtons: [TopButton] = [.inbox, .findFriends, .profile]
    #else
    private static let socialTopButtons: [TopButton] = []
    #endif

    static func topBarButtons(on page: HomePage, editingPins: Bool, scrolledAway: Bool, covered: Bool) -> [TopButton] {
        let buttons: [TopButton]
        switch page {
        case .library: buttons = editingPins ? [.finishEditing] : [.favorites, .settings]
        case .social: buttons = socialTopButtons
        }
        let stays = buttons.contains(.finishEditing)
        return covered || (scrolledAway && !stays) ? [] : buttons
    }

    enum TabTapAgain: Equatable {
        case openSearch, toggleInbox, nothing
    }

    static func tapAgain(on page: HomePage, atRoot: Bool, searchOpen: Bool) -> TabTapAgain {
        guard atRoot, !searchOpen else { return .nothing }
        switch page {
        case .library: return .openSearch
        case .social: return .toggleInbox
        }
    }

    static func badgeText(_ count: Int) -> String? {
        guard count > 0 else { return nil }
        return count > 99 ? "99+" : "\(count)"
    }
}

enum HomeScroll: Hashable {
    case library, social, inbox

    static func shown(_ page: HomePage, inboxOpen: Bool) -> HomeScroll {
        switch page {
        case .library: .library
        case .social: inboxOpen ? .inbox : .social
        }
    }
}

struct HomeChrome: Equatable {
    private(set) var shown: HomeScroll = .library
    private var away: Set<HomeScroll> = []

    var hidden: Bool { away.contains(shown) }

    mutating func scrolled(_ place: HomeScroll, away isAway: Bool) {
        if isAway { away.insert(place) } else { away.remove(place) }
    }

    mutating func show(_ place: HomeScroll) {
        shown = place
    }
}
