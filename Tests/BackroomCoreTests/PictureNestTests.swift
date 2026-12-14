import Foundation
import Testing
@testable import BackroomCore

struct PictureNestTests {

    @Test func columnAndBox() {
        #expect(near(Picture.columnPadding(329), 20.47, within: 0.01), "column card padding \(Picture.columnPadding(329))")
        #expect(near(Picture.boxCorner(height: 33.32), 16.66, within: 0.01) && near(Picture.boxCorner(height: 60), 26, within: 0.01), "a box takes Apple's 26, or a pill when it is shorter than 52")
    }

    @Test func topBarPictureIsACircle() {
        #expect(near(Picture.corner(32, .topBar), 16, within: 0.01), "a top-bar profile picture is a circle: its corner is half its side, \(Picture.corner(32, .topBar))")
        #expect(Picture.corner(32, .topBar) > Picture.corner(32, .person), "only the top bar's picture is round; others keep the profile corner")
    }

    private func card(_ name: String, _ side: CGFloat, padding: CGFloat, picture: CGFloat, container: CGFloat) {
        let nest = Picture.card(side)
        #expect(near(nest.padding, padding, within: 0.01) && near(nest.picture, picture, within: 0.01) && near(nest.container, container, within: 0.01),
                "\(name) card: padding \(nest.padding) picture \(nest.picture) container \(nest.container), wanted \(padding) / \(picture) / \(container)")
        #expect(near(Picture.corner(side, .card), nest.picture, within: 0.01), "\(name) art drawn in the card does not take the card's corner")
        #expect(near(Picture.card(side * 4).padding, nest.padding * 2, within: 0.01), "\(name) padding does not grow at half speed")
    }

    @Test func cards() {
        card("chips and stats hold", 22, padding: 5.66, picture: 4.92, container: 10.58)
        card("replied", 40, padding: 7.63, picture: 8.95, container: 16.58)
        card("history, sent, settings rows", 44, padding: 8.00, picture: 9.84, container: 17.84)
        card("account", 60, padding: 9.34, picture: 13.42, container: 22.76)
        card("recap", 64, padding: 9.65, picture: 14.32, container: 23.97)
        card("duplicate", 297, padding: 20.78, picture: 13.63, container: 26)
    }
}
