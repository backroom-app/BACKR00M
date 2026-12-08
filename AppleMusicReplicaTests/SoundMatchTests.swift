import XCTest
@testable import Backroom

final class SoundMatchTests: XCTestCase {
    private let rate = SoundMatch.sampleRate

    private func noise(_ i: Int) -> Float {
        var x = UInt64(i) &* 2862933555777941757 &+ 3037000493
        x ^= x >> 29
        return Float(Int64(bitPattern: x) % 10000) / 10000
    }

    private func song(seconds: Double = 60, seed: UInt64 = 1, lead: Int = 0, volume: Float = 1, width: Float = 1,
                      extra: (Int, Double) -> Float = { _, _ in 0 }) -> SoundMatch.Audio {
        var g = seed
        let notes: [Double] = (0..<64).map { _ in
            g = g &* 6364136223846793005 &+ 1442695040888963407
            return 110 * pow(2, Double((g >> 33) % 24) / 12)
        }
        let n = Int(seconds * rate)
        var left = [Float](repeating: 0, count: n + lead), right = left
        for i in 0..<n {
            let t = Double(i) / rate
            let beat = Int(t * 2)
            let env = Float(exp(-(t * 2 - Double(beat)) * 3))
            let f = notes[beat % 64]
            let lead = Float(sin(2 * .pi * f * t)) * 0.3 * env
            let pad = Float(sin(2 * .pi * f * 1.5 * t)) * 0.1
            let kick: Float = beat % 2 == 0 ? Float(sin(2 * .pi * 55 * t)) * env * 0.4 : 0
            let add = extra(i, t)
            left[i] = (lead + kick + pad * (1 + width) / 2 + add) * volume
            right[i] = (lead + kick + pad * (1 - width) / 2 + add) * volume
        }
        if lead > 0 {
            left = [Float](repeating: 0, count: lead) + left.prefix(n)
            right = [Float](repeating: 0, count: lead) + right.prefix(n)
        }
        return SoundMatch.Audio(left: left, right: right)
    }

    func testIdenticalAudioIsSame() {
        XCTAssertTrue(SoundMatch.compare(song(), song()).isSame)
    }

    func testLeadInAndVolumeAreForgiven() {
        XCTAssertTrue(SoundMatch.compare(song(), song(lead: 3333, volume: 0.7)).isSame)
    }

    func testAddedHiHatIsDifferent() {
        let hats = song { i, t in
            let phase = t * 4 - floor(t * 4)
            return self.noise(i) * 0.05 * Float(exp(-phase * 40))
        }
        XCTAssertFalse(SoundMatch.compare(song(), hats).isSame)
    }

    func testChangedVerseIsDifferent() {
        let verse = song { _, t in t > 20 && t < 26 ? Float(sin(2 * .pi * 300 * t)) * 0.2 : 0 }
        XCTAssertFalse(SoundMatch.compare(song(), verse).isSame)
    }

    func testAddedSynthIsDifferent() {
        let synth = song { _, t in Float(sin(2 * .pi * 880 * t)) * 0.05 }
        XCTAssertFalse(SoundMatch.compare(song(), synth).isSame)
    }

    func testOtherSongIsDifferent() {
        XCTAssertFalse(SoundMatch.compare(song(), song(seed: 9)).isSame)
    }

    func testLongerVersionIsDifferent() {
        XCTAssertFalse(SoundMatch.compare(song(), song(seconds: 70)).isSame)
    }
}
