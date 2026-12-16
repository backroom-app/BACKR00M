import Foundation

enum Dissolve {
    struct Look: Equatable, Sendable {
        let opacity: Double
        let scale: Double
        let blur: Double
    }

    static let appearSeconds = 0.4

    static func look(hidden: Bool, reduceMotion: Bool) -> Look {
        guard hidden else { return Look(opacity: 1, scale: 1, blur: 0) }
        return reduceMotion ? Look(opacity: 0, scale: 1, blur: 0) : Look(opacity: 0, scale: 1.25, blur: 24)
    }
}
