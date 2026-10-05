import XCTest
@testable import AppleMusicReplica

/// The LRC parser is the lyric path shared by sidecar files and LRCLIB —
/// pure text in, `Lyrics` out. These lock the shapes the review called out:
/// multi-timestamp lines, metadata tags, and fraction-digit handling.
/// @MainActor: LyricsService (and parseLRC with it) is main-actor isolated
/// since the resolved-lyrics cache became race-free.
@MainActor
final class LyricsParsingTests: XCTestCase {
    func testTimestampedLinesParse() {
        let lyrics = LyricsService.parseLRC("""
        [00:12.34]First line
        [00:20]Second line
        """)
        XCTAssertEqual(lyrics.lines.count, 2)
        XCTAssertTrue(lyrics.isSynced)
        XCTAssertEqual(lyrics.lines[0].text, "First line")
        XCTAssertEqual(lyrics.lines[0].time ?? 0, 12.34, accuracy: 0.0001)
        XCTAssertEqual(lyrics.lines[1].time ?? 0, 20.0, accuracy: 0.0001)
    }

    func testMultipleTimestampsPerLineExpandToMultipleLines() {
        let lyrics = LyricsService.parseLRC("[00:01.00][00:02.50]Repeated hook")
        XCTAssertEqual(lyrics.lines.count, 2)
        XCTAssertEqual(lyrics.lines[0].time ?? 0, 1.0, accuracy: 0.0001)
        XCTAssertEqual(lyrics.lines[1].time ?? 0, 2.5, accuracy: 0.0001)
        XCTAssertEqual(lyrics.lines[0].text, lyrics.lines[1].text)
    }

    func testMetadataTagsAreSkipped() {
        let lyrics = LyricsService.parseLRC("""
        [ti:Some Title]
        [ar:Some Artist]
        [al:Some Album]
        [00:12.34]Real line
        """)
        XCTAssertEqual(lyrics.lines.count, 1)
        XCTAssertEqual(lyrics.lines[0].text, "Real line")
    }

    func testFractionDigitCounts() {
        // Decimal convention: the digit count sets the denominator power —
        // 2-digit hundredths, 1-digit tenths, 3-digit thousandths.
        let lyrics = LyricsService.parseLRC("""
        [00:01.34]Hundredths
        [00:02.5]Tenths
        [00:03.123]Thousandths
        """)
        XCTAssertEqual(lyrics.lines[0].time ?? 0, 1.34, accuracy: 0.0001)
        XCTAssertEqual(lyrics.lines[1].time ?? 0, 2.5, accuracy: 0.0001)
        XCTAssertEqual(lyrics.lines[2].time ?? 0, 3.123, accuracy: 0.0001)
    }

    func testMinutesBeyondOneHour() {
        let lyrics = LyricsService.parseLRC("[61:00.00]Long track")
        XCTAssertEqual(lyrics.lines[0].time ?? 0, 3660.0, accuracy: 0.001)
    }

    func testUntaggedLinesAreUnsynced() {
        let lyrics = LyricsService.parseLRC("A plain lyric line with no timestamp")
        XCTAssertEqual(lyrics.lines.count, 1)
        XCTAssertNil(lyrics.lines[0].time)
        XCTAssertFalse(lyrics.isSynced)
    }

    func testEmptyTextKeepsNoRows() {
        XCTAssertTrue(LyricsService.parseLRC("").lines.isEmpty)
        XCTAssertTrue(LyricsService.parseLRC("[00:12.00]   ").lines.isEmpty)
    }
}
