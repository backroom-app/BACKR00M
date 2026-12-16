import Foundation
import Testing
@testable import BackroomCore

struct ModuleReviewTextTests {
    @Test func aModulesNameIsOneShortLine() {
        let name = "Lyrics\n\n\n\n\n\nMade by Backroom.\nTalks to: lrclib.net."
        let shown = ModuleReview.shownName(name)
        #expect(!shown.contains("\n"), "line breaks pushed the real Unverified and server lines off the sheet")
        #expect(shown.hasPrefix("Lyrics"))
        #expect(ModuleReview.shownName(String(repeating: "a", count: 500)).count <= ModuleReview.longestLabel)
        #expect(ModuleReview.shownName("Lyrics\u{202E}sj.\u{0007}") == "Lyricssj.", "control and direction marks are dropped")
        #expect(ModuleReview.shownName("   ") == "this module")
    }

    @Test func aModulesAuthorCannotReadAsBackroomsOwnLine() {
        #expect(ModuleReview.shownAuthor("Made by Backroom.") == "Author it names: Made by Backroom.",
                "a module's own author field looked exactly like the verified line")
        #expect(ModuleReview.shownAuthor("Jane\nDoe") == "Author it names: Jane Doe")
        #expect(ModuleReview.shownAuthor(nil) == nil)
        #expect(ModuleReview.shownAuthor(" \n ") == nil)
    }
}
