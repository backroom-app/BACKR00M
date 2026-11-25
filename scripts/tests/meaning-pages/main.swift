import Foundation
var failures = 0
func expect<T: Equatable>(_ actual: T, _ expected: T, _ name: String) {
    if actual != expected { print("FAIL \(name): got \(actual), expected \(expected)"); failures += 1 }
}
let meanings: [String?] = [nil, "A", "A", "A", nil, "B", "B", "C", "A"]
expect(MeaningPages.lines(meanings), [1, 5, 7, 8], "lines sharing one meaning show one page")
expect(MeaningPages.page(of: 2, in: meanings), 0, "holding any line of a shared meaning opens its page")
expect(MeaningPages.page(of: 6, in: meanings), 1, "second line of B opens B")
expect(MeaningPages.page(of: 8, in: meanings), 3, "the same meaning later in the song is its own page")
expect(MeaningPages.lines([nil, nil]), [], "no meanings, no pages")
if failures > 0 { exit(1) }
print("meaning-pages: ok")
