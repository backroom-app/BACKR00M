import XCTest
@testable import Backroom

final class TTMLParserTests: XCTestCase {
    func testOnlyUsableTimesSurvive() {
        let lyrics = TTMLParser.parse("""
        <tt><body><div>\
        <p begin="inf">a</p><p begin="nan">b</p><p begin="-3">c</p><p begin="1e30">d</p><p begin="2">e</p>\
        </div></body></tt>
        """)
        XCTAssertEqual(lyrics?.lines.compactMap(\.time), [2.0])
    }

    func testWordEndThatIsNotANumberFallsBackToItsStart() {
        let lyrics = TTMLParser.parse("""
        <tt><body><div><p begin="1"><span begin="1" end="nan">a</span></p></div></body></tt>
        """)
        XCTAssertEqual(lyrics?.lines.first?.words.map(\.end), [1.0])
    }
}
