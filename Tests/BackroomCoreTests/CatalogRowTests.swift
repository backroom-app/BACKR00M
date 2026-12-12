import Foundation
import Testing
@testable import BackroomCore

struct CatalogRowTests {
    @Test func numbersArriveAsNumbersOrText() {
        #expect(CatalogRow.number(["trackId": 284910350], "trackId") == 284910350)
        #expect(CatalogRow.number(["trackId": 284910350.0], "trackId") == 284910350, "a number sent as a decimal")
        #expect(CatalogRow.number(["trackId": "284910350"], "trackId") == 284910350, "a number sent as text is still read (review c, rootcause-9)")
        #expect(CatalogRow.number(["trackId": "id284910350"], "trackId") == nil, "text that is no number is none")
        #expect(CatalogRow.number([:], "trackId") == nil)
    }

    @Test func aNumberThatIsNoWholeIntIsNone() {
        #expect(CatalogRow.number(["trackId": 284910350.5], "trackId") == nil, "a number with a fraction is no catalog number")
        #expect(CatalogRow.number(["trackId": 9_007_199_254_740_992.0], "trackId") == 9_007_199_254_740_992, "a whole decimal that fits is read")
    }

    @Test func emptyTextIsNone() {
        #expect(CatalogRow.text(["trackName": "Intro"], "trackName") == "Intro")
        #expect(CatalogRow.text(["trackName": ""], "trackName") == nil, "an empty field counts as missing")
        #expect(CatalogRow.text(["trackName": 3], "trackName") == nil, "a number is not text")
    }

    private func icon(_ row: [String: Any]) -> String? {
        CatalogRow.appIcon(row).map { "\($0.id) \($0.art)" }
    }

    @Test func anAppIconTakesTheBigArtElseTheSmall() {
        let big = "https://is1.example/512x512bb.jpg", small = "https://is1.example/100x100bb.jpg"
        #expect(icon(["trackId": 324684580, "artworkUrl512": big, "artworkUrl100": small]) == "324684580 \(big)")
        #expect(icon(["trackId": "324684580", "artworkUrl512": "", "artworkUrl100": small]) == "324684580 \(small)",
                "an app number sent as text and an empty 512 icon still give the app and its 100 icon (review c, rootcause-9)")
        #expect(icon(["trackId": 324684580, "artworkUrl100": small]) == "324684580 \(small)", "no 512 icon falls back too")
        #expect(icon(["artworkUrl512": big]) == nil, "no app number, no icon")
        #expect(icon(["trackId": 324684580, "artworkUrl512": ""]) == nil, "no art, no icon")
    }
}
