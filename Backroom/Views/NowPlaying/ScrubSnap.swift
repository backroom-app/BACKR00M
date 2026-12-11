import Foundation

struct ScrubSnap: Equatable {
    struct Step: Equatable {
        let value: Double
        let buzz: Bool
    }

    let start: Double
    let reach: Double
    private var armed = false
    private var snapped = false

    init(start: Double, reach: Double) {
        self.start = min(max(start, 0), 1)
        self.reach = max(reach, 0)
    }

    var zone: Double {
        min(reach, start / 2, (1 - start) / 2)
    }

    mutating func follow(_ raw: Double) -> Step {
        let inside = zone > 0 && abs(raw - start) <= zone
        guard inside else {
            armed = true
            snapped = false
            return Step(value: raw, buzz: false)
        }
        guard armed else { return Step(value: raw, buzz: false) }
        let buzz = !snapped
        snapped = true
        return Step(value: start, buzz: buzz)
    }
}
