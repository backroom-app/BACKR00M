import Foundation
import Testing

func near(_ actual: Double, _ expected: Double, within tolerance: Double) -> Bool {
    abs(actual - expected) <= tolerance
}

func near(_ actual: CGFloat, _ expected: CGFloat, within tolerance: CGFloat) -> Bool {
    abs(actual - expected) <= tolerance
}

func timed(_ what: String, under limit: TimeInterval, _ body: () -> Void) {
    let started = Date()
    body()
    let took = Date().timeIntervalSince(started)
    if took > limit { Issue.record("\(what) took \(String(format: "%.2f", took)) s") }
}
