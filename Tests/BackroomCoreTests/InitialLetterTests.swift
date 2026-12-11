import Foundation
import Testing
@testable import BackroomCore

struct InitialLetterTests {
    @Test func initialLetter() {
        #expect(InitialLetter.of("maya chen") == "M", "the first letter, as a capital")
        #expect(InitialLetter.of("@nora") == "N", "a handle starts at its first letter")
        #expect(InitialLetter.of("  Eli Brooks") == "E", "spaces before a name are skipped")
        #expect(InitialLetter.of("élodie") == "É", "accented letters stay")
        #expect(InitialLetter.of("") == "", "no name, no letter")
        #expect(InitialLetter.of("You") == "Y", "your own comments show Y")

        let sides: [CGFloat] = [16, 20, 26, 32, 52, 60, 84, 120]
        let shares = sides.map { InitialLetter.size(for: $0) / $0 }
        #expect(shares.allSatisfy { abs($0 - shares[0]) < 0.0001 }, "the letter is the same share of the picture at every size")
        #expect(zip(sides, sides.dropFirst()).allSatisfy { InitialLetter.size(for: $0) < InitialLetter.size(for: $1) }, "a smaller picture never gets a bigger letter")
        #expect(shares[0] > 0.3 && shares[0] < 0.5, "the letter fills about two fifths of the picture")
    }
}
