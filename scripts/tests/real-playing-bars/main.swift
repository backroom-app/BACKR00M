import Foundation

var failures = 0
func check(_ ok: Bool, _ what: String) {
    if !ok {
        print("FAIL: \(what)")
        failures += 1
    }
}

let step = 0.1
let quietThenLoud: [Float] = Array(repeating: 0, count: 10) + Array(repeating: 1, count: 10)
let quiet = LoudnessBars.heights(in: quietThenLoud, secondsPerSample: step, at: 0.5)
check(quiet.count == LoudnessBars.count, "\(LoudnessBars.count) bars")
check(quiet.allSatisfy { $0 < 0.01 }, "a quiet part keeps every bar low")
check(LoudnessBars.heights(in: quietThenLoud, secondsPerSample: step, at: 1.6).allSatisfy { $0 > 0.99 }, "a loud part lifts every bar")
let rising = LoudnessBars.heights(in: quietThenLoud, secondsPerSample: step, at: 1.05)
check((rising.last ?? 0) > 0.99 && (rising.first ?? 1) < 0.01, "the newest moment is on the right: the bars follow the song as it gets loud")
check(zip(rising, rising.dropFirst()).allSatisfy { $0 <= $1 + 1e-9 }, "while the song gets louder the bars rise from right to left")
let steady: [Float] = Array(repeating: 0.5, count: 20)
check(LoudnessBars.heights(in: steady, secondsPerSample: step, at: 1.05) != rising, "the same moment of another song gives other bars: they come from the song, not from the clock")
check(LoudnessBars.heights(in: steady, secondsPerSample: step, at: 0.4) == LoudnessBars.heights(in: steady, secondsPerSample: step, at: 1.7), "a steady song keeps steady bars: no made-up motion")
check(LoudnessBars.heights(in: [], secondsPerSample: step, at: 1).allSatisfy { $0 == 0 }, "no levels, no height")
check(LoudnessBars.heights(in: quietThenLoud, secondsPerSample: step, at: 99).allSatisfy { $0 > 0.99 }, "past the end holds the last level")

let stamp = Date(timeIntervalSinceReferenceDate: 1000)
check(LoudnessBars.playhead(clock: 12, stampedAt: stamp, now: stamp.addingTimeInterval(0.15), playing: false, rate: 1) == 12, "paused: the playhead stays put")
check(abs(LoudnessBars.playhead(clock: 12, stampedAt: stamp, now: stamp.addingTimeInterval(0.15), playing: true, rate: 1) - 12.15) < 1e-9, "playing: the playhead moves on between clock ticks")
check(abs(LoudnessBars.playhead(clock: 12, stampedAt: stamp, now: stamp.addingTimeInterval(0.1), playing: true, rate: 2) - 12.2) < 1e-9, "the playback speed counts")
check(LoudnessBars.playhead(clock: 12, stampedAt: stamp, now: stamp.addingTimeInterval(30), playing: true, rate: 1) <= 12 + LoudnessBars.reach + 1e-9, "a stalled clock is never run far ahead")
check(LoudnessBars.playhead(clock: 12, stampedAt: stamp, now: stamp.addingTimeInterval(-1), playing: true, rate: 1) == 12, "the playhead never runs backward")
if failures > 0 { exit(1) }
print("real-playing-bars: ok")
