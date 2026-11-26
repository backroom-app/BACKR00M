import XCTest
@testable import Backroom

final class SilenceTrimmerTests: XCTestCase {
    private let rate = 44100

    private func writeWav(samples: [Int16], channels: Int = 1, to url: URL) throws {
        var data = Data()
        func append32(_ v: UInt32) { withUnsafeBytes(of: v.littleEndian) { data.append(contentsOf: $0) } }
        func append16(_ v: UInt16) { withUnsafeBytes(of: v.littleEndian) { data.append(contentsOf: $0) } }
        data.append(contentsOf: Array("RIFF".utf8))
        append32(UInt32(36 + samples.count * 2))
        data.append(contentsOf: Array("WAVE".utf8))
        data.append(contentsOf: Array("fmt ".utf8))
        append32(16)
        append16(1)
        append16(UInt16(channels))
        append32(UInt32(rate))
        append32(UInt32(rate * 2 * channels))
        append16(UInt16(2 * channels))
        append16(16)
        data.append(contentsOf: Array("data".utf8))
        append32(UInt32(samples.count * 2))
        for s in samples { append16(UInt16(bitPattern: s)) }
        try data.write(to: url)
    }

    private func tone(at t: Double, amplitude: Double) -> Int16 {
        Int16(max(-32767, min(32767, (amplitude * sin(2 * .pi * 440 * t) * 32767).rounded())))
    }

    private func makeFile(_ name: String, channels: Int = 1, _ sampleAt: (Double) -> Int16, seconds: Double) throws -> URL {
        let count = Int(seconds * Double(rate))
        let samples = (0..<count).flatMap { i in
            Array(repeating: sampleAt(Double(i) / Double(rate)), count: channels)
        }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(name).appendingPathExtension("wav")
        try? FileManager.default.removeItem(at: url)
        try writeWav(samples: samples, channels: channels, to: url)
        return url
    }

    func testStereoTrailingSilenceIsMeasuredInSeconds() async throws {
        let url = try makeFile("silence-trim-stereo-tail", channels: 2, { t in
            t < 2 ? tone(at: t, amplitude: pow(10, -6.0 / 20)) : 0
        }, seconds: 4)
        let analyzed = try await SilenceTrimmer.analyze(url: url)
        let result = try XCTUnwrap(analyzed)
        XCTAssertEqual(result.tailCut, 1.95, accuracy: 0.08,
                       "2s of tone then 2s of silence in a stereo file must trim about 2s at the end, not double")
        XCTAssertLessThan(result.headCut, SilenceTrimmer.TrimResult.negligibleCut)
    }

    func testStereoLeadingSilenceIsMeasuredInSeconds() async throws {
        let url = try makeFile("silence-trim-stereo-head", channels: 2, { t in
            t < 2 ? 0 : tone(at: t, amplitude: pow(10, -6.0 / 20))
        }, seconds: 4)
        let analyzed = try await SilenceTrimmer.analyze(url: url)
        let result = try XCTUnwrap(analyzed)
        XCTAssertEqual(result.headCut, 1.95, accuracy: 0.08,
                       "2s of silence then tone in a stereo file must trim about 2s at the start, not double")
        XCTAssertLessThan(result.tailCut, SilenceTrimmer.TrimResult.negligibleCut)
    }

    func testQuietFadeInIsNotTrimmedAsSilence() async throws {
        let url = try makeFile("silence-trim-fade-in", { t in
            if t < 7 {
                let db = -120 + 114 * (t / 7)
                return tone(at: t, amplitude: pow(10, db / 20))
            }
            return tone(at: t, amplitude: pow(10, -6.0 / 20))
        }, seconds: 10)
        let analyzed = try await SilenceTrimmer.analyze(url: url)
        let result = try XCTUnwrap(analyzed)
        XCTAssertLessThan(result.headCut, SilenceTrimmer.TrimResult.negligibleCut,
                          "a fade-in that rises out of quiet must not be cut as silence")
    }

    func testTrueSilenceIntroIsStillTrimmed() async throws {
        let url = try makeFile("silence-trim-true-silence", { t in
            t < 3 ? 0 : tone(at: t, amplitude: pow(10, -6.0 / 20))
        }, seconds: 10)
        let analyzed = try await SilenceTrimmer.analyze(url: url)
        let result = try XCTUnwrap(analyzed)
        XCTAssertEqual(result.headCut, 2.95, accuracy: 0.05)
    }

    func testQuietInstrumentalIntroIsNotTrimmed() async throws {
        let url = try makeFile("silence-trim-quiet-intro", { t in
            tone(at: t, amplitude: pow(10, (t < 3 ? -84.0 : -6.0) / 20))
        }, seconds: 8)
        let analyzed = try await SilenceTrimmer.analyze(url: url)
        let result = try XCTUnwrap(analyzed)
        XCTAssertLessThan(result.headCut, SilenceTrimmer.TrimResult.negligibleCut,
                          "a quiet intro is music, not silence")
    }

    func testScanResultsSavedUnderOlderRulesAreDropped() {
        let old = DatabaseStore.SilenceCacheEntry(headCut: 2, tailCut: 0, duration: 10, fileSize: 1, modifiedAt: 1)
        var current = old
        current.rules = SilenceTrimmer.rulesVersion
        let kept = DatabaseStore.currentSilenceEntries(["/old.m4a": old, "/new.m4a": current])
        XCTAssertEqual(Set(kept.keys), ["/new.m4a"])
    }
}
