import Foundation
import Testing
@testable import BackroomCore

struct LyricLineAlignTests {
    let song = ["君の名前は", "", "♪", "  夜に駆ける ", "(...)", "空が青い"]

    @Test func onlyLinesWithWordsAreSent() {
        let ask = LyricLineAlign.ask(song)
        #expect(ask.lines == ["君の名前は", "夜に駆ける", "空が青い"], "blank lines, ♪ and dots are kept out of the request and stay as they are")
        #expect(ask.indices == [0, 3, 5])
        #expect(ask.count == song.count)
    }

    @Test func answersLandOnTheirOwnLines() {
        let ask = LyricLineAlign.ask(song)
        let lines = LyricLineAlign.answer(["Your name", "Racing into the night", "The sky is blue"], to: ask)
        #expect(lines == ["Your name", nil, nil, "Racing into the night", nil, "The sky is blue"], "each answer sits under the line it belongs to, so synced times stay right")
    }

    @Test func aReplyWithOtherLinesIsDropped() {
        let ask = LyricLineAlign.ask(song)
        #expect(LyricLineAlign.answer(["Your name", "Racing into the night"], to: ask) == nil, "a reply that lost a line would shift every line after it")
        #expect(LyricLineAlign.answer(["a", "b", "c", "d"], to: ask) == nil)
        #expect(LyricLineAlign.answer(nil, to: ask) == nil)
        #expect(LyricLineAlign.answer([], to: LyricLineAlign.ask(["", "♪"])) == nil)
    }

    @Test func linesThatComeBackTheSameShowNothing() {
        let ask = LyricLineAlign.ask(["Hello", "Bonjour"])
        #expect(LyricLineAlign.answer(["hello", "Hello"], to: ask) == [nil, "Hello"], "a line already in the target language shows no second copy")
        #expect(LyricLineAlign.answer(["HELLO!", " "], to: ask) == nil, "nothing new to show is no answer")
    }

    @Test func romanizingOnlyWhatIsNotLatin() {
        #expect(LyricLineAlign.needsRomanizing("夜に駆ける"))
        #expect(LyricLineAlign.needsRomanizing("사랑해"))
        #expect(LyricLineAlign.needsRomanizing("Привет"))
        #expect(!LyricLineAlign.needsRomanizing("Café déjà vu"))
        #expect(!LyricLineAlign.needsRomanizing("Ｈｅｌｌｏ 123 ♪"))
        let ask = LyricLineAlign.ask(["Hello", "夜に駆ける"], only: LyricLineAlign.needsRomanizing)
        #expect(ask.lines == ["夜に駆ける"] && ask.indices == [1])
    }

    @Test func languagesCompareByTheirBase() {
        #expect(LyricLineAlign.sameLanguage("en-US", "EN"))
        #expect(!LyricLineAlign.sameLanguage("ja", "en"))
        #expect(!LyricLineAlign.sameLanguage("auto", "en"), "an unknown language is never the phone's")
        #expect(LyricLineAlign.language("zh_Hant") == "zh")
        #expect(LyricLineAlign.language(nil) == nil)
        #expect(LyricLineAlign.language("auto") == nil, "a detector's auto is no language")
        #expect(!LyricLineAlign.sameLanguage("auto", "auto"))
    }

    @Test func longSheetsAreCapped() {
        let ask = LyricLineAlign.ask(Array(repeating: "la", count: 1000))
        #expect(ask.lines.count == LyricLineAlign.mostLines)
    }
}
