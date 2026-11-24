import XCTest
@testable import Backroom

final class SilenceTrimmerTests: XCTestCase {
    private let rate = 44100

    private func writeWav(samples: [Int16], to url: URL) throws {
        var data = Data()
        func append32(_ v: UInt32) { withUnsafeBytes(of: v.littleEndian) { data.append(contentsOf: $0) } }
        func append16(_ v: UInt16) { withUnsafeBytes(of: v.littleEndian) { data.append(contentsOf: $0) } }
        data.append(contentsOf: Array("RIFF".utf8))
        append32(UInt32(36 + samples.count * 2))
        data.append(contentsOf: Array("WAVE".utf8))
        data.append(contentsOf: Array("fmt ".utf8))
        append32(16)
        append16(1)
        append16(1)
        append32(UInt32(rate))
        append32(UInt32(rate * 2))
        append16(2)
        append16(16)
        data.append(contentsOf: Array("data".utf8))
        append32(UInt32(samples.count * 2))
        for s in samples { append16(UInt16(bitPattern: s)) }
        try data.write(to: url)
    }

    private func tone(at t: Double, amplitude: Double) -> Int16 {
        Int16(max(-32767, min(32767, (amplitude * sin(2 * .pi * 440 * t) * 32767).rounded())))
    }

    private func makeFile(_ name: String, _ sampleAt: (Double) -> Int16, seconds: Double) throws -> URL {
        let count = Int(seconds * Double(rate))
        let samples = (0..<count).map { sampleAt(Double($0) / Double(rate)) }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(name).appendingPathExtension("wav")
        try? FileManager.default.removeItem(at: url)
        try writeWav(samples: samples, to: url)
        return url
    }

    func testQuietFadeInIsNotTrimmedAsSilence() async throws {
        let url = try makeFile("silence-trim-fade-in", { t in
            if t < 7 {
                let db = -120 + 114 * (t / 7)
                return tone(at: t, amplitude: pow(10, db / 20))
            }
            return tone(at: t, amplitude: pow(10, -6.0 / 20))
        }, seconds: 10)
        let result = try XCTUnwrap(await SilenceTrimmer.analyze(url: url))
        XCTAssertLessThan(result.headCut, SilenceTrimmer.TrimResult.negligibleCut,
                          "a fade-in that rises out of quiet must not be cut as silence")
    }

    func testTrueSilenceIntroIsStillTrimmed() async throws {
        let url = try makeFile("silence-trim-true-silence", { t in
            t < 3 ? 0 : tone(at: t, amplitude: pow(10, -6.0 / 20))
        }, seconds: 10)
        let result = try XCTUnwrap(await SilenceTrimmer.analyze(url: url))
        XCTAssertEqual(result.headCut, 2.95, accuracy: 0.05)
    }
}
