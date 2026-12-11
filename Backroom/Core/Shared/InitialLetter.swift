import Foundation

enum InitialLetter {
    static func of(_ name: String) -> String {
        guard let first = name.first(where: { $0.isLetter || $0.isNumber }) else { return "" }
        return String(first).uppercased()
    }

    static func size(for side: CGFloat) -> CGFloat {
        side * Design.Shared.initialLetterShare
    }
}
