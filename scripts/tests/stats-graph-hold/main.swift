import Foundation

var failures = 0
@MainActor func expect<T: Equatable>(_ got: T, _ want: T, _ what: String) {
    if got != want {
        print("FAIL \(what): got \(got), want \(want)")
        failures += 1
    }
}

let width: CGFloat = 300
let bars = 30
expect(StatsGraphHold.bar(at: 0, width: width, count: bars), 0, "the finger at the left edge holds the first bar")
expect(StatsGraphHold.bar(at: 155, width: width, count: bars), 15, "the finger over a bar holds that bar")
expect((0..<30).map { StatsGraphHold.bar(at: CGFloat($0) * 10 + 5, width: width, count: bars) }, (0..<30).map { Optional($0) },
       "sliding across the bars moves the card one bar at a time")
expect(StatsGraphHold.bar(at: -40, width: width, count: bars), 0, "sliding past the left edge keeps the first bar")
expect(StatsGraphHold.bar(at: 400, width: width, count: bars), 29, "sliding past the right edge keeps the last bar")
expect(StatsGraphHold.bar(at: 10, width: width, count: 0), nil, "no bars, no card")
expect(StatsGraphHold.center(of: 15, width: width, count: bars), 155, "the card points at the middle of the held bar")
expect(StatsGraphHold.cardLeft(center: 155, width: width, card: 186, overhang: 8), 62, "the card sits centered over a bar in the middle")
expect(StatsGraphHold.cardLeft(center: 5, width: width, card: 186, overhang: 8), -8, "the card stops at the left edge")
expect(StatsGraphHold.cardLeft(center: 295, width: width, card: 186, overhang: 8), 122, "the card stops at the right edge")
exit(failures == 0 ? 0 : 1)
