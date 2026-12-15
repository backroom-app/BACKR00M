import Foundation

enum ProfileColor: String, CaseIterable, Sendable {
    case red, orange, yellow, green, mint, teal, cyan, blue, indigo, purple, pink, gray

    static let picks: [ProfileColor] = allCases.filter { $0 != .gray }

    static func of(_ key: String) -> ProfileColor {
        guard !key.isEmpty else { return .gray }
        let sum = key.unicodeScalars.reduce(UInt64(5381)) { ($0 &* 33) &+ UInt64($1.value) }
        return picks[Int(sum % UInt64(picks.count))]
    }
}
