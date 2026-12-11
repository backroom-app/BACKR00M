import Foundation
import Testing
@testable import BackroomCore

struct FavoriteSymbolTests {
    @Test func symbolsAndTitles() {
        #expect(FavoriteSymbol.action(false) == "star", "Favorite menu item on a song that is not a favorite shows an empty star")
        #expect(FavoriteSymbol.action(true) == "star.slash", "Unfavorite menu item shows a slashed star")
        #expect(FavoriteSymbol.actionTitle(false) == "Favorite", "not a favorite offers Favorite")
        #expect(FavoriteSymbol.actionTitle(true) == "Unfavorite", "a favorite offers Unfavorite")
        #expect(FavoriteSymbol.state(false) == "star", "star button on a song that is not a favorite is empty")
        #expect(FavoriteSymbol.state(true) == "star.fill", "star button on a favorite is filled")
    }
}
