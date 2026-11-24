import XCTest
@testable import Backroom

/// The string rules that decide which tracker rows are kept and how their
/// free-form columns are read. Pins the cases the doc comments promise.
final class TrackerRulesTests: XCTestCase {

    func testSecondsParsesClockStrings() {
        XCTAssertEqual(TrackerRules.seconds("3:25"), 205)
        XCTAssertEqual(TrackerRules.seconds("1:02:03"), 3723)
        XCTAssertNil(TrackerRules.seconds(nil))
        XCTAssertNil(TrackerRules.seconds("N/A"))
    }

    func testLowQualityNeedsAnUnmistakableMarker() {
        XCTAssertTrue(TrackerRules.isLowQuality("Low Quality"))
        XCTAssertTrue(TrackerRules.isLowQuality("128kbps"))
        XCTAssertTrue(TrackerRules.isLowQuality("96"))
        // A dual listing keeps the row: the better decode wins.
        XCTAssertFalse(TrackerRules.isLowQuality("128/320"))
        // The number must stand alone, not sit inside a longer digit run.
        XCTAssertFalse(TrackerRules.isLowQuality("Z1116"))
        XCTAssertFalse(TrackerRules.isLowQuality("320"))
        XCTAssertFalse(TrackerRules.isLowQuality("CD Quality"))
        XCTAssertFalse(TrackerRules.isLowQuality(nil))
    }

    func testFeaturedArtistsReadsTitleThenCredits() {
        XCTAssertEqual(TrackerRules.featuredArtists(in: "Carti - Brand New (feat. NBA YoungBoy)"), "NBA YoungBoy")
        XCTAssertEqual(TrackerRules.featuredArtists(in: "Song", credits: ["ft. Uzi"]), "Uzi")
        // A producer tag is not a feature.
        XCTAssertNil(TrackerRules.featuredArtists(in: "Song (prod. Pi'erre Bourne)"))
    }

    func testSplitTitleFeatureMovesFeatTagOutOfTitle() {
        let paren = TrackerRules.splitTitleFeature("Might (feat. Gunna)")
        XCTAssertEqual(paren.title, "Might")
        XCTAssertEqual(paren.featured, "Gunna")
        let ft = TrackerRules.splitTitleFeature("Pain 1993 [ft. All Stars]")
        XCTAssertEqual(ft.title, "Pain 1993")
        XCTAssertEqual(ft.featured, "All Stars")
        let bare = TrackerRules.splitTitleFeature("Watch featuring Travis Scott")
        XCTAssertEqual(bare.title, "Watch")
        XCTAssertEqual(bare.featured, "Travis Scott")
    }

    func testSplitTitleFeatureLeavesWithAndPlainTitles() {
        let with = TrackerRules.splitTitleFeature("Dancing with Myself")
        XCTAssertEqual(with.title, "Dancing with Myself")
        XCTAssertNil(with.featured)
        let plain = TrackerRules.splitTitleFeature("Neon Lights")
        XCTAssertEqual(plain.title, "Neon Lights")
        XCTAssertNil(plain.featured)
    }

    func testTrackerDateTakesFirstFullDateElseBareYear() {
        let calendar = Calendar(identifier: .gregorian)
        func ymd(_ string: String) -> [Int]? {
            TrackerRules.trackerDate(string).map {
                let c = calendar.dateComponents([.year, .month, .day], from: $0)
                return [c.year ?? 0, c.month ?? 0, c.day ?? 0]
            }
        }
        XCTAssertEqual(ymd("Jan 3, 2018"), [2018, 1, 3])
        XCTAssertEqual(ymd("Dec 6, 2017(Carti)Jan 3, 2018(Uzi)"), [2017, 12, 6])
        XCTAssertEqual(ymd("??? ??, 2018"), [2018, 1, 1])
        // A day range is not a full date: it falls back to the year.
        XCTAssertEqual(ymd("Jan 3-4, 2018"), [2018, 1, 1])
        XCTAssertNil(ymd(""))
        XCTAssertNil(ymd("unknown"))
    }
}
