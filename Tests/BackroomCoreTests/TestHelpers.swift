import Foundation
import Testing

func near(_ actual: Double, _ expected: Double, within tolerance: Double) -> Bool {
    abs(actual - expected) <= tolerance
}

func near(_ actual: CGFloat, _ expected: CGFloat, within tolerance: CGFloat) -> Bool {
    abs(actual - expected) <= tolerance
}

func threadSeconds() -> TimeInterval {
    var now = timespec()
    clock_gettime(CLOCK_THREAD_CPUTIME_ID, &now)
    return TimeInterval(now.tv_sec) + TimeInterval(now.tv_nsec) / 1_000_000_000
}

func timed(_ what: String, under limit: TimeInterval, _ body: () -> Void) {
    let started = threadSeconds()
    body()
    let took = threadSeconds() - started
    if took > limit { Issue.record("\(what) took \(String(format: "%.2f", took)) s of this thread's time") }
}
