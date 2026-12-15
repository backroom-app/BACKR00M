import Foundation
import Testing
@testable import BackroomCore

struct DescriptionTextTests {

    @Test func appleTagsNeverShowRaw() {
        let shown = DescriptionText.shown("Since <i>Whole Lotta Red</i>, <b>loud</b> &amp; proud.")
        #expect(shown == "Since *Whole Lotta Red*, loud & proud.", "Apple's <i> becomes italics and other tags go: \(shown ?? "nil")")
        #expect(DescriptionText.shown("A <I CLASS=\"x\">Name</I> here")?.contains("<") == false, "upper-case tags go too")
    }

    @Test func cleanTextIsKeptAsIs() {
        let markdown = DescriptionText.markdown(fromHTML: "a &lt;b&gt; c")
        #expect(DescriptionText.shown(markdown) == markdown, "already cleaned text is not cleaned twice: \(markdown)")
        #expect(DescriptionText.shown("Plain bio.") == "Plain bio.")
        #expect(DescriptionText.shown("   ") == nil)
        #expect(DescriptionText.shown(nil) == nil)
    }

    @Test func aboutShowsAppleFirstThenWikipedia() {
        let wiki = DescriptionSource.note(wikipedia: WikipediaText(text: "A rapper.", title: "Ken Carson"))
        let about = DescriptionText.about(apple: "Atlanta <i>rager</i>.", wikipedia: wiki)
        #expect(about == "Atlanta *rager*.\n\nA rapper.\n\n[From Wikipedia](https://en.wikipedia.org/wiki/Ken_Carson)", "\(about ?? "nil")")
    }

    @Test func oneSourceShowsAlone() {
        let wiki = DescriptionSource.note(wikipedia: WikipediaText(text: "A rapper.", title: "Ken Carson"))
        #expect(DescriptionText.about(apple: nil, wikipedia: wiki) == wiki)
        #expect(DescriptionText.about(apple: "Only Apple.", wikipedia: nil) == "Only Apple.")
        #expect(DescriptionText.about(apple: " ", wikipedia: nil) == nil)
        #expect(DescriptionText.about(apple: nil, wikipedia: nil) == nil)
    }
}
