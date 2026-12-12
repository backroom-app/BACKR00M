import Foundation

enum BarMotion: Equatable, Sendable {
    case system
    case spring(mass: Double, stiffness: Double, damping: Double, velocity: Double)
    case curve(x1: Double, y1: Double, x2: Double, y2: Double, seconds: Double)

    static func following(_ found: BarMotion?, inheritedSeconds: Double) -> BarMotion {
        switch found {
        case .spring?: return found ?? .system
        case .curve(_, _, _, _, let seconds)? where seconds > 0: return found ?? .system
        default: break
        }
        guard inheritedSeconds > 0 else { return .system }
        return .curve(x1: 0.42, y1: 0, x2: 0.58, y2: 1, seconds: inheritedSeconds)
    }
}
