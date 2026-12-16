import Foundation

enum Dissolve {
    struct Look: Equatable, Sendable {
        let opacity: Double
        let scale: Double
        let blur: Double
    }

    static let appearSeconds = 0.4

    static func look(hidden: Bool, reduceMotion: Bool) -> Look {
        hidden ? Look(opacity: 0, scale: 1.25, blur: 24) : Look(opacity: 1, scale: 1, blur: 0)
    }
}
