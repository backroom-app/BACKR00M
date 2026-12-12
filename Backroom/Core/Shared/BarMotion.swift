import Foundation

enum BarMotion: Equatable, Sendable {
    case system
    case spring(mass: Double, stiffness: Double, damping: Double, velocity: Double)
    case curve(x1: Double, y1: Double, x2: Double, y2: Double, seconds: Double)

    static func following(_ found: BarMotion?, inheritedSeconds: Double) -> BarMotion {
        .system
    }
}
