import Foundation
import Testing
@testable import BackroomCore

struct TagFoldTests {
    @Test func tagFoldedTrimsAndIgnoresCaseAndAccents() {
        #expect("  Beyoncé \n".tagFolded == "beyonce", "spaces, newlines, accents and case are dropped")
        #expect("ÉMILE".tagFolded == "emile", "capital accents fold")
        #expect("a b".tagFolded == "a b", "inner spaces stay")
        #expect("   ".tagFolded == "", "only spaces fold to nothing")
    }

    @Test func searchFoldedDropsEveryApostrophe() {
        #expect("Don't".searchFolded == "dont", "a straight apostrophe is dropped")
        #expect("Don\u{2019}t".searchFolded == "dont", "a curly closing quote is dropped")
        #expect("Don\u{2018}t".searchFolded == "dont", "a curly opening quote is dropped")
        #expect("Don\u{02BC}t".searchFolded == "dont", "a modifier apostrophe is dropped")
        #expect("Don`t".searchFolded == "dont", "a backtick is dropped")
        #expect("Rock \u{2019}n\u{2019} Roll".searchFolded == "rock n roll", "apostrophes drop and spaces stay")
        #expect("Dont".searchFolded == "Don't".searchFolded, "with and without an apostrophe match")
    }

    @Test func searchFoldedKeepsOtherPunctuation() {
        #expect("AC-DC".searchFolded == "ac-dc", "a dash stays")
        #expect(" Café ".searchFolded == "cafe", "trimming and accents still apply")
    }
}
