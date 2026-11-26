import XCTest
@testable import Backroom

final class AudioEnvelopeTests: XCTestCase {
    private let envelope = AudioEnvelope(secondsPerSample: 0.1, low: [0, 1], mid: [1, 0], high: [0.5, 0.5],
                                         rawRMS: 0, rawPeak: 0, waveformBars: [])

    func testPowersInterpolatesBetweenSamples() {
        XCTAssertEqual(envelope.powers(at: 0.05), SIMD4<Float>(0.5, 0.5, 0.5, 0))
    }

    func testPowersClampsOutsideTheTrack() {
        XCTAssertEqual(envelope.powers(at: -1), SIMD4<Float>(0, 1, 0.5, 0))
        XCTAssertEqual(envelope.powers(at: 10), SIMD4<Float>(1, 0, 0.5, 0))
    }

    func testPowersOfEmptyEnvelopeIsZero() {
        let empty = AudioEnvelope(secondsPerSample: 0.1, low: [], mid: [], high: [], rawRMS: 0, rawPeak: 0, waveformBars: [])
        XCTAssertEqual(empty.powers(at: 1), .zero)
    }

    func testBarsScaleFromFloorToOne() {
        let bars = AudioEnvelope.scrubberBars(from: [0, 0.25, 1, 1])
        XCTAssertEqual(bars.count, 68)
        XCTAssertEqual(bars[0], 0.18, accuracy: 0.001)
        XCTAssertEqual(bars[17], 0.59, accuracy: 0.001)
        XCTAssertEqual(bars[34], 1.0, accuracy: 0.001)
        XCTAssertEqual(bars[67], 1.0, accuracy: 0.001)
    }

    func testPlaceholderBarsAreFixedPerSeed() {
        let bars = AudioEnvelope.syntheticBars(seed: "pin")
        XCTAssertEqual(bars.count, 68)
        XCTAssertEqual(bars[0], 0.2809, accuracy: 0.001)
        XCTAssertEqual(bars[1], 0.3466, accuracy: 0.001)
        XCTAssertEqual(bars[2], 0.3921, accuracy: 0.001)
        XCTAssertEqual(bars[33], 0.6575, accuracy: 0.001)
        XCTAssertEqual(bars[67], 0.3887, accuracy: 0.001)
        XCTAssertEqual(AudioEnvelope.syntheticBars(seed: "other")[0], 0.5452, accuracy: 0.001)
    }

    func testMissingFileGivesNil() async {
        let missing = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).m4a")
        let env = await AudioEnvelope.load(url: missing)
        XCTAssertNil(env)
    }
}
