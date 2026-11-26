import AVFoundation
import XCTest
@testable import Backroom

final class SilenceTrimFormatTests: XCTestCase {
    private func scratch(_ ext: String) -> URL {
        FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathExtension(ext)
    }

    private func crc8(_ bytes: [UInt8]) -> UInt8 {
        var crc: UInt8 = 0
        for byte in bytes {
            crc ^= byte
            for _ in 0..<8 { crc = crc & 0x80 != 0 ? (crc << 1) ^ 0x07 : crc << 1 }
        }
        return crc
    }

    private func crc16(_ bytes: [UInt8]) -> UInt16 {
        var crc: UInt16 = 0
        for byte in bytes {
            crc ^= UInt16(byte) << 8
            for _ in 0..<8 { crc = crc & 0x8000 != 0 ? (crc << 1) ^ 0x8005 : crc << 1 }
        }
        return crc
    }

    private func utf8Number(_ n: Int) -> [UInt8] {
        if n < 0x80 { return [UInt8(n)] }
        if n < 0x800 { return [0xC0 | UInt8(n >> 6), 0x80 | UInt8(n & 0x3F)] }
        return [0xE0 | UInt8(n >> 12), 0x80 | UInt8((n >> 6) & 0x3F), 0x80 | UInt8(n & 0x3F)]
    }

    private func flacFrame(number: Int, value: Int16) -> [UInt8] {
        var frame: [UInt8] = [0xFF, 0xF8, 0xC9, 0x08]
        frame += utf8Number(number)
        frame.append(crc8(frame))
        frame += [0x00, UInt8(UInt16(bitPattern: value) >> 8), UInt8(UInt16(bitPattern: value) & 0xFF)]
        let crc = crc16(frame)
        return frame + [UInt8(crc >> 8), UInt8(crc & 0xFF)]
    }

    private func flacFile(silentFrames: Int, loudFrames: Int, title: String) -> Data {
        let total = UInt64((silentFrames + loudFrames) * 4096)
        var info: [UInt8] = [0x10, 0x00, 0x10, 0x00, 0, 0, 0, 0, 0, 0]
        let rate: UInt64 = 44_100
        let packed = rate << 44 | 0 << 41 | 15 << 36 | total
        for shift in stride(from: 56, through: 0, by: -8) { info.append(UInt8((packed >> UInt64(shift)) & 0xFF)) }
        info += [UInt8](repeating: 0, count: 16)
        var bytes = Array("fLaC".utf8) + [0x00, 0x00, 0x00, 34] + info
        let vendor = Array("test".utf8)
        let comment = Array("TITLE=\(title)".utf8)
        var block: [UInt8] = []
        func le32(_ v: Int) { block += [UInt8(v & 0xFF), UInt8((v >> 8) & 0xFF), UInt8((v >> 16) & 0xFF), UInt8(v >> 24)] }
        le32(vendor.count); block += vendor; le32(1); le32(comment.count); block += comment
        bytes += [0x84, 0x00, UInt8(block.count >> 8), UInt8(block.count & 0xFF)] + block
        for n in 0..<(silentFrames + loudFrames) { bytes += flacFrame(number: n, value: n < silentFrames ? 0 : 8000) }
        return Data(bytes)
    }

    private func mp3File(frames: Int, title: String) -> Data {
        let text = [UInt8(0)] + Array(title.utf8)
        let tag = Array("TIT2".utf8) + [0, 0, 0, UInt8(text.count), 0, 0] + text
        var bytes = Array("ID3".utf8) + [3, 0, 0, 0, 0, 0, UInt8(tag.count)] + tag
        for _ in 0..<frames { bytes += [0xFF, 0xFB, 0x90, 0xC0] + [UInt8](repeating: 0, count: 413) }
        return Data(bytes)
    }

    private func seconds(_ url: URL) async throws -> Double {
        try await AVURLAsset(url: url).load(.duration).seconds
    }

    func testFlacIsTrimmedAndKeepsItsTags() async throws {
        let url = scratch("flac")
        try flacFile(silentFrames: 32, loudFrames: 22, title: "Keep Me").write(to: url)
        let before = try await seconds(url)
        let trimmed = try await SilenceTrimmer.trim(url: url, headCut: 2.0, tailCut: 0)
        let after = try await seconds(trimmed)
        XCTAssertEqual(before - after, 2.0, accuracy: 0.1)
        XCTAssertNotNil(try Data(contentsOf: trimmed).range(of: Data("TITLE=Keep Me".utf8)))
    }

    func testMp3IsTrimmedAndKeepsItsTags() async throws {
        let url = scratch("mp3")
        try mp3File(frames: 115, title: "Keep Me").write(to: url)
        let before = try await seconds(url)
        let trimmed = try await SilenceTrimmer.trim(url: url, headCut: 1.0, tailCut: 0.5)
        let after = try await seconds(trimmed)
        XCTAssertEqual(before - after, 1.5, accuracy: 0.1)
        XCTAssertNotNil(try Data(contentsOf: trimmed).range(of: Data("Keep Me".utf8)))
    }

    func testCuttingTheStartMovesLyricTimingWithIt() {
        XCTAssertEqual(SilenceTrimmer.lyricOffset(was: 0, afterHeadCut: 2.5), 2.5)
        XCTAssertEqual(SilenceTrimmer.lyricOffset(was: -1, afterHeadCut: 2.5), 1.5)
        XCTAssertEqual(SilenceTrimmer.lyricOffset(was: 0.5, afterHeadCut: 0), 0.5)
    }
}
