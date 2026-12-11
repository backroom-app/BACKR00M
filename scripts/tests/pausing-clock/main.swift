import Foundation

var failures = 0
func expect(_ actual: Double, _ expected: Double, _ name: String) {
    if abs(actual - expected) > 0.0001 { print("FAIL \(name): got \(actual), expected \(expected)"); failures += 1 }
}

var clock = PausingClock()
expect(clock.time(at: 100), 0, "a clock that never ran stays at zero")
clock.run(true, at: 100)
expect(clock.time(at: 103), 3, "running counts the time on screen")
clock.run(false, at: 105)
expect(clock.time(at: 500), 5, "paused, the tiles hold still however long the app is away")
clock.run(true, at: 500)
expect(clock.time(at: 500), 5, "back on screen, they start where they stopped")
expect(clock.time(at: 502), 7, "and move on from there")
clock.run(true, at: 501)
expect(clock.time(at: 502), 7, "running twice changes nothing")
clock.run(false, at: 503)
clock.run(false, at: 600)
expect(clock.time(at: 700), 8, "pausing twice changes nothing")
clock.run(true, at: 50)
expect(clock.time(at: 40), 8, "a clock set back never runs the tiles backwards")
if failures > 0 { exit(1) }
print("pausing clock ok")
