import Foundation
import Testing
@testable import BackroomCore

struct ProfileColorTests {
    @Test func appleColorsOnly() {
        #expect(ProfileColor.allCases.map(\.rawValue) == ["red", "orange", "yellow", "green", "mint", "teal", "cyan", "blue", "indigo", "purple", "pink", "gray"],
                "profile pictures use Apple's system colors by name, never hand-picked hex values")
        #expect(!ProfileColor.picks.contains(.gray), "a person gets a color, gray is only for no name")
        #expect(ProfileColor.of("") == .gray, "no name or id, gray")
    }

    @Test func samePersonSameColor() {
        #expect(ProfileColor.of("maya") == ProfileColor.of("maya"), "one person keeps one color")
        let names = (0..<200).map { "person-\($0)" }
        let used = Set(names.map(ProfileColor.of))
        #expect(used.count >= ProfileColor.picks.count - 1, "many people spread over the system colors")
    }
}
