import Foundation

enum EmailCode {
    static let shortest = 6
    static let longest = 10
    private static let lengths = shortest...longest

    static func digits(in text: String) -> String {
        String(allDigits(in: text).prefix(longest))
    }

    static func canSubmit(_ code: String) -> Bool {
        lengths.contains(code.count)
    }

    static func submits(from old: String, to new: String) -> Bool {
        guard new.allSatisfy({ isDigit($0) || $0.isWhitespace || $0 == "-" }) else { return false }
        let before = digits(in: old).count
        let after = allDigits(in: new).count
        guard lengths.contains(after), after > before else { return false }
        return after == longest || after - before > 1
    }

    static func boxes(for code: String) -> Int {
        max(shortest, min(code.count, longest))
    }

    private static func isDigit(_ character: Character) -> Bool {
        (character.wholeNumberValue ?? 10) < 10
    }

    private static func allDigits(in text: String) -> String {
        text.compactMap { character in
            character.wholeNumberValue.flatMap { $0 < 10 ? String($0) : nil }
        }.joined()
    }
}
