import Foundation

var failures = 0
func check(_ ok: Bool, _ what: String) {
    if !ok {
        print("FAIL: \(what)")
        failures += 1
    }
}

let step = 0.1
let zeros: [Float] = Array(repeating: 0, count: 20)
let ones: [Float] = Array(repeating: 1, count: 20)
let quietThenLoud: [Float] = Array(repeating: 0, count: 10) + Array(repeating: 1, count: 10)
func bands(_ low: [Float], _ mid: [Float], _ high: [Float], at time: Double) -> [Double] {
    LoudnessBars.bands(low: low, mid: mid, high: high, secondsPerSample: step, at: time)
}
let bass = bands(ones, zeros, zeros, at: 1)
check(bass.count == LoudnessBars.count, "\(LoudnessBars.count) bars")
check(bass.first! > 0.99 && bass.last! < 0.01, "a bass-only moment lifts the left (low) bar and leaves the right (high) bar down")
let treble = bands(zeros, zeros, ones, at: 1)
check(treble.last! > 0.99 && treble.first! < 0.01, "a treble-only moment lifts the right (high) bar and leaves the left (low) bar down")
let middle = bands(zeros, ones, zeros, at: 1)
check(middle[LoudnessBars.count / 2] > 0.99 && middle.first! < 0.01 && middle.last! < 0.01, "a mid-only moment lifts the middle bar only")
check(zip(bass, bass.dropFirst()).allSatisfy { $0 >= $1 - 1e-9 }, "bars run from low on the left to high on the right")
check(bands(zeros, zeros, zeros, at: 1).allSatisfy { $0 < 0.01 }, "a quiet part keeps every bar low")
check(bands(quietThenLoud, quietThenLoud, quietThenLoud, at: 1.6).allSatisfy { $0 > 0.99 }, "a loud part in every band lifts every bar")
check(bands(quietThenLoud, zeros, zeros, at: 0.4) != bands(quietThenLoud, zeros, zeros, at: 1.6), "the bars follow the song's moment: they come from the song, not from the clock")
let steady: [Float] = Array(repeating: 0.5, count: 20)
check(bands(steady, steady, steady, at: 0.4) == bands(steady, steady, steady, at: 1.7), "a steady song keeps steady bars: no made-up motion")
check(bands([], [], [], at: 1).allSatisfy { $0 == 0 }, "no levels, no height")
check(bands(quietThenLoud, quietThenLoud, quietThenLoud, at: 99).allSatisfy { $0 > 0.99 }, "past the end holds the last level")

let stamp = Date(timeIntervalSinceReferenceDate: 1000)
check(LoudnessBars.playhead(clock: 12, stampedAt: stamp, now: stamp.addingTimeInterval(0.15), playing: false, rate: 1) == 12, "paused: the playhead stays put")
check(abs(LoudnessBars.playhead(clock: 12, stampedAt: stamp, now: stamp.addingTimeInterval(0.15), playing: true, rate: 1) - 12.15) < 1e-9, "playing: the playhead moves on between clock ticks")
check(abs(LoudnessBars.playhead(clock: 12, stampedAt: stamp, now: stamp.addingTimeInterval(0.1), playing: true, rate: 2) - 12.2) < 1e-9, "the playback speed counts")
check(LoudnessBars.playhead(clock: 12, stampedAt: stamp, now: stamp.addingTimeInterval(30), playing: true, rate: 1) <= 12 + LoudnessBars.reach + 1e-9, "a stalled clock is never run far ahead")
check(LoudnessBars.playhead(clock: 12, stampedAt: stamp, now: stamp.addingTimeInterval(-1), playing: true, rate: 1) == 12, "the playhead never runs backward")
if failures > 0 { exit(1) }
print("real-playing-bars: ok")
