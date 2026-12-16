import Foundation
import Testing
@testable import BackroomCore

struct AgentWheelTests {
    private let radius = 82.0
    private let tile = 34.0

    @Test func tenSlotsThirtySixDegreesApart() {
        #expect(AgentWheel.slotCount == 10)
        #expect(AgentWheel.slotDegrees == 36)
        let slots = AgentWheel.slots(rotation: 0, radius: radius, tile: tile)
        #expect(slots.count == 10)
        #expect(abs(slots[0].x) < 0.001 && abs(slots[0].y + radius) < 0.001, "slot 0 starts at the top of the wheel")
        for slot in slots {
            #expect(abs(hypot(slot.x, slot.y) - radius) < 0.001, "every slot sits on the wheel's radius")
        }
    }

    @Test func theWheelIsCutThreeFifthsDown() {
        #expect(AgentWheel.cutShare == 0.6)
        #expect(abs(AgentWheel.cut(radius: radius) - radius * 0.2) < 0.001)
        #expect(abs(AgentWheel.height(radius: radius, tile: tile) - (radius + tile / 2 + radius * 0.2)) < 0.001)
        let bottom = AgentWheel.slots(rotation: 180, radius: radius, tile: tile)[0]
        #expect(!bottom.shown, "the bottom of the wheel is below the cut")
        #expect(AgentWheel.slots(rotation: 0, radius: radius, tile: tile)[0].shown, "the top of the wheel shows")
    }

    @Test func iconsSwapOnlyWhileHidden() {
        var rotation = -1500.0
        while rotation < 1500 {
            let now = AgentWheel.slots(rotation: rotation, radius: radius, tile: tile)
            let next = AgentWheel.slots(rotation: rotation + 0.25, radius: radius, tile: tile)
            for (a, b) in zip(now, next) where a.agent != b.agent {
                #expect(!a.shown && !b.shown, "slot \(a.index) changed from \(a.agent) to \(b.agent) in sight at \(rotation)")
            }
            rotation += 0.25
        }
    }

    @Test func iconsRepeatInOrderAroundTheWheel() {
        for rotation in stride(from: -720.0, through: 720, by: 7.5) {
            let shown = AgentWheel.slots(rotation: rotation, radius: radius, tile: tile)
                .filter(\.shown)
                .sorted { atan2($0.x, -$0.y) < atan2($1.x, -$1.y) }
            for (a, b) in zip(shown, shown.dropFirst()) {
                let next = (a.agent.rawValue + 1) % AgentWheel.Agent.allCases.count
                #expect(b.agent.rawValue == next, "\(a.agent) is followed by \(b.agent) at \(rotation)")
            }
        }
        #expect(AgentWheel.Agent.allCases.map(\.name) == ["Claude", "Codex", "Antigravity", "OpenCode", "Pi", "Devin", "Cursor"])
        #expect(AgentWheel.Agent.claude.asset == "AgentIcon-Claude")
    }

    @Test func spinsSlowlyAndDragsWithTheFinger() {
        #expect(AgentWheel.spun(from: 10, seconds: 2, still: false) == 16, "about 3 degrees a second")
        #expect(AgentWheel.spun(from: 10, seconds: 2, still: true) == 10, "Reduce Motion keeps it still")
        #expect(AgentWheel.spun(from: 10, seconds: -5, still: false) == 10)
        let center = (x: 100.0, y: 100.0)
        let top = (x: 100.0, y: 18.0), right = (x: 182.0, y: 100.0), left = (x: 18.0, y: 100.0)
        #expect(abs(AgentWheel.turned(from: top, to: right, center: center) - 90) < 0.001, "the wheel turns with the finger around its middle")
        #expect(abs(AgentWheel.turned(from: top, to: left, center: center) + 90) < 0.001)
        #expect(abs(AgentWheel.turned(from: left, to: (x: 100.0, y: 182.0), center: center) + 90) < 0.001, "crossing the bottom takes the short way round")
        #expect(AgentWheel.turned(from: top, to: top, center: center) == 0)
        #expect(AgentWheel.page.absoluteString == "https://joinbackroom.app/agents")
    }
}
