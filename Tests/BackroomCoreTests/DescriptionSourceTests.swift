import Foundation
import Testing
@testable import BackroomCore

struct DescriptionSourceTests {

    private func wiki(_ text: String = "A rap album.", title: String = "More Chaos") -> WikipediaText {
        WikipediaText(text: text, title: title)
    }

    @Test func appleComesFirst() {
        let pick = DescriptionSource.pick(apple: "Apple says", wikipedia: wiki())
        #expect(pick?.origin == .apple && pick?.text == "Apple says", "Apple's description wins when it has one")
    }

    @Test func wikipediaWhenAppleHasNone() {
        for apple in [nil, "", "   \n"] as [String?] {
            let pick = DescriptionSource.pick(apple: apple, wikipedia: wiki())
            #expect(pick?.origin == .wikipedia, "no Apple text falls back to Wikipedia")
        }
        #expect(DescriptionSource.pick(apple: nil, wikipedia: nil) == nil, "neither source shows nothing")
        #expect(DescriptionSource.pick(apple: nil, wikipedia: wiki("  ")) == nil, "an empty Wikipedia text shows nothing")
    }

    @Test func wikipediaTextIsCredited() {
        let pick = DescriptionSource.pick(apple: nil, wikipedia: wiki("It has *stars*.", title: "More Chaos"))
        #expect(pick?.text.contains("From [Wikipedia](https://en.wikipedia.org/wiki/More_Chaos)") == true, "a small credit with a link")
        #expect(pick?.text.contains("\\*stars\\*") == true, "plain text is not read as markdown")
        let apple = DescriptionSource.pick(apple: "Apple says", wikipedia: wiki())
        #expect(apple?.text.contains("Wikipedia") == false, "Apple's text carries no Wikipedia credit")
    }

    @Test func wikiLinkEncodesTitle() {
        #expect(wiki(title: "Hall & Oates (album)").link?.absoluteString == "https://en.wikipedia.org/wiki/Hall_%26_Oates_(album)")
    }

    @Test func albumCandidatesNeedSameTitleAndAnAlbum() {
        let search = Data("""
        {"search":[
         {"id":"Q1","label":"More Chaos","description":"2025 studio album by Ken Carson"},
         {"id":"Q2","label":"More Chaos","description":"film"},
         {"id":"Q3","label":"Other Chaos","description":"studio album by X"},
         {"id":"Q4","label":"more chaos","description":"mixtape album"}]}
        """.utf8)
        #expect(DescriptionSource.albumCandidates(inSearch: search, title: "More Chaos") == ["Q1", "Q4"])
    }

    private let entity = Data("""
    {"entities":{"Q1":{"claims":{
      "P31":[{"mainsnak":{"datavalue":{"value":{"id":"Q482994"}}}}],
      "P175":[{"mainsnak":{"datavalue":{"value":{"id":"Q99"}}}}]},
      "sitelinks":{"enwiki":{"title":"More Chaos"}}}}}
    """.utf8)

    @Test func albumMatchNeedsAlbumInstanceAndPerformer() {
        #expect(DescriptionSource.isAlbum(inEntity: entity, id: "Q1", performer: "Q99"))
        #expect(!DescriptionSource.isAlbum(inEntity: entity, id: "Q1", performer: "Q100"), "another performer is no match")
        let single = Data(String(decoding: entity, as: UTF8.self).replacingOccurrences(of: "Q482994", with: "Q134556").utf8)
        #expect(!DescriptionSource.isAlbum(inEntity: single, id: "Q1", performer: "Q99"), "a single is no album")
        #expect(!DescriptionSource.isAlbum(inEntity: Data("{}".utf8), id: "Q1", performer: "Q99"))
    }

    @Test func englishTitleFromSitelinks() {
        #expect(DescriptionSource.englishTitle(inEntity: entity, id: "Q1") == "More Chaos")
        #expect(DescriptionSource.englishTitle(inEntity: Data("{\"entities\":{\"Q1\":{}}}".utf8), id: "Q1") == nil)
    }

    @Test func summaryIsPlainAndSkipsDisambiguation() {
        let ok = Data("{\"type\":\"standard\",\"title\":\"More Chaos\",\"extract\":\"  A rap\\n album. \"}".utf8)
        #expect(DescriptionSource.summary(in: ok) == WikipediaText(text: "A rap album.", title: "More Chaos"))
        let dis = Data("{\"type\":\"disambiguation\",\"title\":\"Chaos\",\"extract\":\"Chaos may refer to\"}".utf8)
        #expect(DescriptionSource.summary(in: dis) == nil)
        #expect(DescriptionSource.summary(in: Data("{\"extract\":\"\"}".utf8)) == nil)
    }

    @Test func missesAreNotRepeatedForAWhile() {
        #expect(DescriptionSource.isFresh(found: false, age: 60 * 60))
        #expect(!DescriptionSource.isFresh(found: false, age: 8 * 24 * 60 * 60))
        #expect(DescriptionSource.isFresh(found: true, age: 20 * 24 * 60 * 60))
        #expect(!DescriptionSource.isFresh(found: true, age: 40 * 24 * 60 * 60))
    }
}
