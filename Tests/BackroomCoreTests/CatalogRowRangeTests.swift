import Foundation
import Testing
@testable import BackroomCore

struct CatalogRowRangeTests {
    @Test func aJSONNumberTooLargeForIntIsNoneNotACrash() throws {
        let row = try #require(JSONSerialization.jsonObject(with: Data(#"{"trackId": 1e20, "collectionId": -1e20}"#.utf8)) as? [String: Any])
        #expect(CatalogRow.number(row, "trackId") == nil, "a JSON number too large for Int is none, not a crash (review M10)")
        #expect(CatalogRow.number(row, "collectionId") == nil, "nor one too small")
    }

    @Test func aDecimalThatIsNoNumberIsNone() {
        #expect(CatalogRow.number(["trackId": Double.infinity], "trackId") == nil)
        #expect(CatalogRow.number(["trackId": -Double.infinity], "trackId") == nil)
        #expect(CatalogRow.number(["trackId": Double.nan], "trackId") == nil)
    }

    @Test func anAppIconWithANumberTooLargeIsNone() {
        #expect(CatalogRow.appIcon(["trackId": 1e20, "artworkUrl512": "https://is1.example/512x512bb.jpg"]) == nil)
    }
}
