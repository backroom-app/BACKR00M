import Foundation

var failed = 0
func check(_ ok: Bool, _ what: String) {
    if !ok { failed += 1; print("FAIL: \(what)") }
}

check(InitialLetter.of("maya chen") == "M", "the first letter, as a capital")
check(InitialLetter.of("@nora") == "N", "a handle starts at its first letter")
check(InitialLetter.of("  Eli Brooks") == "E", "spaces before a name are skipped")
check(InitialLetter.of("élodie") == "É", "accented letters stay")
check(InitialLetter.of("") == "", "no name, no letter")
check(InitialLetter.of("You") == "Y", "your own comments show Y")

let sides: [CGFloat] = [16, 20, 26, 32, 52, 60, 84, 120]
let shares = sides.map { InitialLetter.size(for: $0) / $0 }
check(shares.allSatisfy { abs($0 - shares[0]) < 0.0001 }, "the letter is the same share of the picture at every size")
check(zip(sides, sides.dropFirst()).allSatisfy { InitialLetter.size(for: $0) < InitialLetter.size(for: $1) }, "a smaller picture never gets a bigger letter")
check(shares[0] > 0.3 && shares[0] < 0.5, "the letter fills about two fifths of the picture")

if failed > 0 { print("\(failed) failed"); exit(1) }
print("initial-letter: all passed")
