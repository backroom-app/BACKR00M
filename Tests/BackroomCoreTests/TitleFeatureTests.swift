import Foundation
import Testing
@testable import BackroomCore

@Suite(.timeLimit(.minutes(1)))
struct TitleFeatureTests {
    private func split(_ title: String) -> [String?] {
        let result = TrackerRules.splitTitleFeature(title)
        return [result.title, result.featured]
    }

    private func timed(_ what: String, _ body: () -> Void) {
        let started = Date()
        body()
        let took = Date().timeIntervalSince(started)
        if took > 3 { Issue.record("\(what) took \(String(format: "%.2f", took)) s") }
    }

    @Test func featureForms() {
        #expect(split("Song (feat. X)") == ["Song", "X"], "a bracketed feature splits off")
        #expect(split("A ft. B") == ["A", "B"], "a bare ft. splits off")
        #expect(split("Artist feat. Other") == ["Artist", "Other"], "a bare feat. splits off")
        #expect(split("Song [ft. X & Y]") == ["Song", "X & Y"], "a square-bracket feature splits off")
        #expect(split("Song featuring X") == ["Song", "X"], "featuring splits off")
        #expect(split("Song (Feat. X) ") == ["Song", "X"], "case and a trailing space don't matter")
        #expect(split("Song  (feat X)") == ["Song", "X"], "two spaces before the bracket and no dot")
        #expect(split("Song\t(feat. X)") == ["Song", "X"], "a tab before the bracket")
        #expect(split("Song (with X)") == ["Song (with X)", nil], "with is not a title feature")
        #expect(split("Tyler, The Creator") == ["Tyler, The Creator", nil], "a name with no feature stays whole")
        #expect(split("Feat. X") == ["Feat. X", nil], "nothing before the feature keeps the title whole")
        #expect(split("Left (feat. X) Right") == ["Left (feat. X) Right", nil], "a feature in the middle stays put")
        #expect(split("Swifty") == ["Swifty", nil], "a plain title stays whole")
    }

    @Test func hugeInputs() {
        let spaces = "A" + String(repeating: " ", count: 200_000) + "B"
        timed("a 200,000-character run of spaces") {
            #expect(split(spaces) == [spaces, nil], "a huge run of spaces is left alone")
        }
        let feature = "A ft" + String(repeating: " ", count: 200_000) + "x\ny"
        timed("a 200,000-character ft credit with a line break") {
            #expect(split(feature) == [feature, nil], "a huge ft credit is left alone")
        }
        let underCap = "A" + String(repeating: " ", count: TagText.longest - 2) + "B"
        timed("2,000 titles of \(TagText.longest) characters with a run of spaces") {
            for _ in 0..<2_000 { _ = TrackerRules.splitTitleFeature(underCap) }
        }
        let featureUnderCap = "A ft" + String(repeating: " ", count: TagText.longest - 10) + "x\ny"
        timed("20 ft credits of \(TagText.longest) characters with a line break") {
            for _ in 0..<20 { _ = TrackerRules.splitTitleFeature(featureUnderCap) }
        }
        #expect(split("Song ft. X\n") == ["Song", "X"], "a feature before a final line break splits off")
        #expect(split("Song ft. X\nY") == ["Song ft. X\nY", nil], "a feature followed by another line stays put")
    }
}
