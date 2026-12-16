import Foundation
import Testing
@testable import BackroomCore

struct FloatingCircleTests {
    private func buttons(_ page: HomePage, editing: Bool = false, scrolled: Bool = false, covered: Bool = false) -> [HomePage.TopButton] {
        HomePage.topBarButtons(on: page, editingPins: editing, scrolledAway: scrolled, covered: covered)
    }

    @Test func homePages() {
        #expect(HomePage.shown == [.library, .social], "only Library and Social are swipe pages; Settings opens from Library's gear (got \(HomePage.shown))")

        #expect(buttons(.library) == [.favorites, .settings], "Library's top bar has the Favorites star next to the gear (got \(buttons(.library)))")
        #expect(HomePage.TopButton.settings.symbol(favorites: 0) == "gearshape", "Library's Settings button is a gear, not •••")
        #expect(HomePage.TopButton.favorites.symbol(favorites: 3) == "star.fill", "the Favorites star is filled with favorites")
        #expect(HomePage.TopButton.favorites.symbol(favorites: 0) == "star", "the Favorites star is an outline with no favorites")
        #expect(buttons(.social) == [.inbox, .findFriends, .profile], "Social has the Inbox arrow, the search button and the picture (owner, Dec 16: the Inbox arrow belongs in the toolbar)")
        #expect(HomePage.TopButton.findFriends.symbol(favorites: 0) == "magnifyingglass", "Social's search button is the magnifying glass")

        let every: [HomePage.TopButton] = [.finishEditing, .favorites, .settings, .inbox, .findFriends, .profile]
        #expect(every.allSatisfy { !($0.symbol(favorites: 5) ?? "").contains("bell") }, "no top-bar button is a bell")
        #expect(every.allSatisfy { !($0.symbol(favorites: 5) ?? "").contains("ellipsis") }, "no top-bar button on the home pages is •••")

        for page in HomePage.shown {
            for editing in [false, true] {
                #expect(buttons(page, editing: editing).count <= HomePage.topBarSlots,
                      "\(page.title)\(editing ? " while editing pins" : ""): its buttons fit the top bar's fixed slots, so the bar never re-lays out the title when the page changes")
            }
        }
        #expect(HomePage.shown.contains { buttons($0).count == HomePage.topBarSlots },
                "the fixed slots are as wide as the fullest page, no wider, so the cluster keeps one width while swiping")

        #expect(buttons(.library, editing: true) == [.finishEditing], "editing pins puts the checkmark in place of the star and gear")
        #expect(buttons(.social, editing: true) == [.inbox, .findFriends, .profile], "editing pins changes only Library's buttons")
        #expect(buttons(.social, scrolled: true).isEmpty && buttons(.library, scrolled: true).isEmpty, "scrolled down, the buttons go away with the title")
        #expect(buttons(.library, editing: true, scrolled: true) == [.finishEditing], "the checkmark stays while pins are edited, even scrolled down")
        #expect(buttons(.library, covered: true).isEmpty && buttons(.social, covered: true).isEmpty, "under Search no top-bar button shows")

        #expect(HomePage.tapAgain(on: .library, atRoot: true, searchOpen: false) == .openSearch, "tapping the Library tab again on Library opens Search")
        #expect(HomePage.tapAgain(on: .social, atRoot: true, searchOpen: false) == .toggleInbox, "tapping the Library tab again on Social opens the Inbox")
        #expect(HomePage.tapAgain(on: .library, atRoot: false, searchOpen: false) == .nothing, "with a page pushed, tapping the tab again only goes back (iOS)")
        #expect(HomePage.tapAgain(on: .library, atRoot: true, searchOpen: true) == .nothing, "with Search already open, tapping the tab again opens nothing more")

        #expect(HomePage.badgeText(7) == "7" && HomePage.badgeText(99) == "99", "a small notification count shows as is on the Library tab")
        #expect(HomePage.badgeText(1500) == "99+", "a big notification count shows 99+")
        #expect(HomePage.badgeText(100) == "99+", "a hundred notifications show 99+")
        #expect(HomePage.badgeText(0) == nil, "no notifications, no badge")
    }
}
