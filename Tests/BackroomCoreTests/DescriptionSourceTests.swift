import Foundation
import Testing
@testable import BackroomCore

struct DescriptionSourceTests {

    private func wiki(_ text: String = "A rap album.", title: String = "More Chaos") -> WikipediaText {
        WikipediaText(text: text, title: title)
    }

    @Test func wikipediaIsOnlyABottomNote() {
        let note = DescriptionSource.note(wikipedia: wiki("It has *stars*.", title: "More Chaos"))
        #expect(note?.hasSuffix("\n\n[From Wikipedia](https://en.wikipedia.org/wiki/More_Chaos)") == true, "both words of From Wikipedia are the link")
        #expect(note?.contains("\\*stars\\*") == true, "plain text is not read as markdown")
        #expect(DescriptionSource.note(wikipedia: nil) == nil, "no Wikipedia text shows no note")
        #expect(DescriptionSource.note(wikipedia: wiki("  ")) == nil, "an empty Wikipedia text shows no note")
    }

    @Test func wikiLinkEncodesTitle() {
        #expect(wiki(title: "Hall & Oates (album)").link?.absoluteString == "https://en.wikipedia.org/wiki/Hall_%26_Oates_(album)")
    }

    @Test func moduleAnswerIsPlainText() {
        #expect(DescriptionSource.moduleText(["text": "  A rap\n album. ", "title": "More Chaos"]) == WikipediaText(text: "A rap album.", title: "More Chaos"), "the module's summary is folded to one plain line")
        #expect(DescriptionSource.moduleText(["text": "  ", "title": "More Chaos"]) == nil, "an empty summary is no answer")
        #expect(DescriptionSource.moduleText(["text": "A rap album.", "title": " "]) == nil, "a summary without its page title cannot be credited")
        #expect(DescriptionSource.moduleText(["text": "A rap album."]) == nil, "a summary without its page title cannot be credited")
        #expect(DescriptionSource.moduleText(nil) == nil, "a module that answers null gives nothing")
    }

    @Test func missesAreNotRepeatedForAWhile() {
        #expect(DescriptionSource.isFresh(found: false, age: 60 * 60))
        #expect(!DescriptionSource.isFresh(found: false, age: 8 * 24 * 60 * 60))
        #expect(DescriptionSource.isFresh(found: true, age: 20 * 24 * 60 * 60))
        #expect(!DescriptionSource.isFresh(found: true, age: 40 * 24 * 60 * 60))
    }
}
