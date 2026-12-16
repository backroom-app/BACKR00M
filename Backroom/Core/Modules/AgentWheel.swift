import Foundation

enum AgentWheel {
    enum Agent: Int, CaseIterable, Sendable {
        case claude, codex, antigravity, openCode, pi, devin, cursor

        var name: String {
            switch self {
            case .claude: "Claude"
            case .codex: "Codex"
            case .antigravity: "Antigravity"
            case .openCode: "OpenCode"
            case .pi: "Pi"
            case .devin: "Devin"
            case .cursor: "Cursor"
            }
        }

        var asset: String { "AgentIcon-" + name }

        var fallbackIcon: String {
            switch self {
            case .claude: "sparkles"
            case .codex: "chevron.left.forwardslash.chevron.right"
            case .antigravity: "arrow.up.circle"
            case .openCode: "terminal"
            case .pi: "function"
            case .devin: "hammer"
            case .cursor: "cursorarrow"
            }
        }
    }

    struct Slot: Equatable, Sendable {
        let index: Int
        let x: Double
        let y: Double
        let agent: Agent
        let shown: Bool
    }

    static let slotCount = 10
    static let slotDegrees = 360.0 / Double(slotCount)
    static let cutShare = 0.6
    static let degreesPerSecond = 3.0
    static let page = URL(string: "https://joinbackroom.app/agents")!
    static let title = "Connect Your Agent"
    static let line = "Tap the wheel to send yourself the Agents page. Your agent turns any platform or GitHub repo into a module, and it shows up here."

    static func cut(radius: Double) -> Double {
        radius * (2 * cutShare - 1)
    }

    static func height(radius: Double, tile: Double) -> Double {
        radius + tile / 2 + cut(radius: radius)
    }

    static func width(radius: Double, tile: Double) -> Double {
        radius * 2 + tile
    }

    static func center(radius: Double, tile: Double) -> (x: Double, y: Double) {
        (radius + tile / 2, radius + tile / 2)
    }

    static func shown(y: Double, radius: Double, tile: Double) -> Bool {
        y - tile / 2 < cut(radius: radius)
    }

    static func agent(slot index: Int, rotation: Double) -> Agent {
        let position = rotation + Double(index) * slotDegrees
        let lap = Int(((position - 180) / 360).rounded(.down))
        let passed = lap * slotCount + (slotCount - 1 - index)
        let count = Agent.allCases.count
        return Agent(rawValue: ((-passed % count) + count) % count) ?? .claude
    }

    static func slots(rotation: Double, radius: Double, tile: Double) -> [Slot] {
        (0..<slotCount).map { index in
            let radians = (rotation + Double(index) * slotDegrees) * .pi / 180
            let x = radius * sin(radians)
            let y = -radius * cos(radians)
            return Slot(index: index, x: x, y: y,
                        agent: agent(slot: index, rotation: rotation),
                        shown: shown(y: y, radius: radius, tile: tile))
        }
    }

    static func turned(from start: (x: Double, y: Double), to now: (x: Double, y: Double),
                       center: (x: Double, y: Double)) -> Double {
        let degrees = (angle(of: now, center: center) - angle(of: start, center: center)).truncatingRemainder(dividingBy: 360)
        if degrees > 180 { return degrees - 360 }
        if degrees <= -180 { return degrees + 360 }
        return degrees
    }

    private static func angle(of point: (x: Double, y: Double), center: (x: Double, y: Double)) -> Double {
        atan2(point.x - center.x, center.y - point.y) * 180 / .pi
    }

    static func spun(from start: Double, seconds: Double, still: Bool) -> Double {
        still ? start : start + max(seconds, 0) * degreesPerSecond
    }
}
