import Foundation
import Testing
@testable import BackroomCore

struct LyricShownTests {
    @Test func underKeepsTheOriginalBig() {
        let lines = LyricShown.lines(text: "君の名前は", romanized: "kimi no namae wa", hasWords: true, romanizedMain: false)
        #expect(lines == LyricShown.Lines(big: "君の名前は", small: "kimi no namae wa", wordSynced: true), "Under (the default): the original is the big, synced line")
    }

    @Test func mainMakesTheRomanizedLineBig() {
        let lines = LyricShown.lines(text: "君の名前は", romanized: "kimi no namae wa", hasWords: true, romanizedMain: true)
        #expect(lines.big == "kimi no namae wa" && lines.small == "君の名前は", "Main: the romanized line is big, the original small under it")
        #expect(!lines.wordSynced, "word timings belong to the original's words, so the big romanized line lights up as a whole line")
    }

    @Test func noRomanizedLineChangesNothing() {
        for main in [true, false] {
            #expect(LyricShown.lines(text: "Hello", romanized: nil, hasWords: true, romanizedMain: main) == LyricShown.Lines(big: "Hello", small: nil, wordSynced: true))
            #expect(LyricShown.lines(text: "Hello", romanized: "  ", hasWords: false, romanizedMain: main) == LyricShown.Lines(big: "Hello", small: nil, wordSynced: false))
        }
    }
}
