import Foundation
import Testing
@testable import BackroomCore

struct TrackerTextTests {
    func ymd(_ string: String?) -> [Int]? {
        let calendar = Calendar(identifier: .gregorian)
        return TrackerRules.trackerDate(string).map {
            let c = calendar.dateComponents([.year, .month, .day], from: $0)
            return [c.year ?? 0, c.month ?? 0, c.day ?? 0]
        }
    }

    @Test func lengths() {
        #expect(TrackerRules.seconds("3:25") == 205, "minutes and seconds")
        #expect(TrackerRules.seconds("1:02:03") == 3723, "hours")
        #expect(TrackerRules.seconds(nil) == nil, "no length")
        #expect(TrackerRules.seconds("N/A") == nil, "a marking is no length")
        #expect(TrackerRules.seconds("3:25 ") == 205, "trailing space")
        #expect(TrackerRules.seconds("3:25 (OG)") == 205, "a note after the length")
        #expect(TrackerRules.seconds("3:??") == nil, "unknown seconds is no length")
        #expect(TrackerRules.seconds("3:") == nil, "missing seconds is no length")
        #expect(TrackerRules.isLongEnough("0:19") == false, "a snippet is not a recording")
        #expect(TrackerRules.isLongEnough("0:20"), "twenty seconds is a recording")
        #expect(TrackerRules.isLongEnough("0:19.9") == false, "a snippet just under twenty seconds is not a recording")
        #expect(TrackerRules.isLongEnough(nil), "an unknown length keeps the row")
        #expect(TrackerRules.isLongEnough("3:??"), "unknown seconds keeps the row")
        #expect(TrackerRules.isDeadMarking("Not Available"), "dead marking")
        #expect(TrackerRules.isDeadMarking("N/A"), "dead marking short")
        #expect(TrackerRules.isDeadMarking("High Quality") == false, "a quality label is not dead")
    }

    @Test func quality() {
        #expect(TrackerRules.isLowQuality("Low Quality"), "low label")
        #expect(TrackerRules.isLowQuality("128kbps"), "128 kbps")
        #expect(TrackerRules.isLowQuality("128KBPS"), "128 KBPS upper case")
        #expect(TrackerRules.isLowQuality("96"), "bare 96")
        #expect(TrackerRules.isLowQuality("128/320") == false, "dual listing keeps the row")
        #expect(TrackerRules.isLowQuality("Z1116") == false, "digits inside a longer run")
        #expect(TrackerRules.isLowQuality("320") == false, "320")
        #expect(TrackerRules.isLowQuality("CD Quality") == false, "CD quality")
        #expect(TrackerRules.isLowQuality(nil) == false, "blank quality")
        #expect(TrackerRules.isLowQuality("24/96") == false, "a hi-res sample rate is not a bitrate")
        #expect(TrackerRules.isLowQuality("24-bit 96kHz") == false, "kHz is a sample rate")
        #expect(TrackerRules.isLowQuality("24-bit/96.0kHz") == false, "a decimal kHz is a sample rate")
        #expect(TrackerRules.isLowQuality("320/128") == false, "dual listing either order keeps the row")
        #expect(TrackerRules.isLowQuality("96 kbps"), "96 kbps")
    }

    @Test func titlesAndFeatures() {
        #expect(TrackerRules.splitArtistPrefix("Lil Uzi Vert - No Mercy").artist == "Lil Uzi Vert", "prefix artist")
        #expect(TrackerRules.splitArtistPrefix("Lil Uzi Vert - No Mercy").title == "No Mercy", "prefix title")
        #expect(TrackerRules.splitArtistPrefix(" Song ").artist == nil, "no prefix")
        #expect(TrackerRules.splitArtistPrefix("A - ").title == "A -", "empty half keeps the title")

        #expect(TrackerRules.featuredArtists(in: "Carti - Brand New (feat. NBA YoungBoy)") == "NBA YoungBoy", "title feature")
        #expect(TrackerRules.featuredArtists(in: "Song", credits: ["ft. Uzi"]) == "Uzi", "credit feature")
        #expect(TrackerRules.featuredArtists(in: "Song", credits: ["(with Gunna)"]) == "Gunna", "credit in brackets")
        #expect(TrackerRules.featuredArtists(in: "Song (prod. Pi'erre Bourne)") == nil, "a producer is not a feature")
        #expect(TrackerRules.splitTitleFeature("Might (feat. Gunna)").title == "Might", "paren title")
        #expect(TrackerRules.splitTitleFeature("Might (feat. Gunna)").featured == "Gunna", "paren feature")
        #expect(TrackerRules.splitTitleFeature("Pain 1993 [ft. All Stars]").featured == "All Stars", "bracket feature")
        #expect(TrackerRules.splitTitleFeature("Watch featuring Travis Scott").title == "Watch", "bare featuring")
        #expect(TrackerRules.splitTitleFeature("Dancing with Myself").featured == nil, "with is not split")
    }

    @Test func dates() {
        #expect(ymd("Jan 3, 2018") == [2018, 1, 3], "full date")
        #expect(ymd("Dec 6, 2017(Carti)Jan 3, 2018(Uzi)") == [2017, 12, 6], "first full date wins")
        #expect(ymd("??? ??, 2018") == [2018, 1, 1], "bare year")
        #expect(ymd("Jan 3-4, 2018") == [2018, 1, 1], "a day range falls back to the year")
        #expect(ymd("September 9 2019") == [2019, 9, 9], "long month name")
        #expect(ymd("") == nil, "empty")
        #expect(ymd(nil) == nil, "missing")
    }
}
