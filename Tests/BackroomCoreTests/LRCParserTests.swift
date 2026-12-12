import Foundation
import Testing
@testable import BackroomCore

struct LRCParserTests {
    private func near(_ value: TimeInterval?, _ expected: TimeInterval, within tolerance: TimeInterval = 0.0001) -> Bool {
        abs((value ?? 0) - expected) <= tolerance
    }

    @Test func timestampedLinesParse() throws {
        let lyrics = LRCParser.parse("""
        [00:12.34]First line
        [00:20]Second line
        """)
        try #require(lyrics.lines.count == 2, "two timed lines give two rows")
        #expect(lyrics.isSynced, "timed lines make a synced sheet")
        #expect(lyrics.lines[0].text == "First line", "the text after the tag is kept")
        #expect(near(lyrics.lines[0].time, 12.34), "a tag with hundredths reads its time")
        #expect(near(lyrics.lines[1].time, 20.0), "a tag with no fraction reads whole seconds")
    }

    @Test func multipleTimestampsPerLineExpandToMultipleLines() throws {
        let lyrics = LRCParser.parse("[00:01.00][00:02.50]Repeated hook")
        try #require(lyrics.lines.count == 2, "each tag on a line gives its own row")
        #expect(near(lyrics.lines[0].time, 1.0), "the first tag keeps its time")
        #expect(near(lyrics.lines[1].time, 2.5), "the second tag keeps its time")
        #expect(lyrics.lines[0].text == lyrics.lines[1].text, "both rows share the line's text")
    }

    @Test func metadataTagsAreSkipped() throws {
        let lyrics = LRCParser.parse("""
        [ti:Some Title]
        [ar:Some Artist]
        [al:Some Album]
        [00:12.34]Real line
        """)
        try #require(lyrics.lines.count == 1, "title, artist and album tags give no rows")
        #expect(lyrics.lines[0].text == "Real line", "the timed line is kept")
    }

    @Test func fractionDigitCounts() throws {
        let lyrics = LRCParser.parse("""
        [00:01.34]Hundredths
        [00:02.5]Tenths
        [00:03.123]Thousandths
        """)
        try #require(lyrics.lines.count == 3, "each timed line gives a row")
        #expect(near(lyrics.lines[0].time, 1.34), "two digits are hundredths")
        #expect(near(lyrics.lines[1].time, 2.5), "one digit is tenths")
        #expect(near(lyrics.lines[2].time, 3.123), "three digits are thousandths")
    }

    @Test func minutesBeyondOneHour() throws {
        let lyrics = LRCParser.parse("[61:00.00]Long track")
        try #require(lyrics.lines.count == 1, "a long track's line gives a row")
        #expect(near(lyrics.lines[0].time, 3660.0, within: 0.001), "minutes past an hour count in full")
    }

    @Test func untaggedLinesAreUnsynced() throws {
        let lyrics = LRCParser.parse("A plain lyric line with no timestamp")
        try #require(lyrics.lines.count == 1, "a plain line is kept")
        #expect(lyrics.lines[0].time == nil, "a plain line has no time")
        #expect(!lyrics.isSynced, "a sheet with no times is not synced")
    }

    @Test func emptyTextKeepsNoRows() {
        #expect(LRCParser.parse("").lines.isEmpty, "empty text gives no rows")
        #expect(LRCParser.parse("[00:12.00]   ").lines.isEmpty, "a tag with only spaces gives no rows")
    }
}
