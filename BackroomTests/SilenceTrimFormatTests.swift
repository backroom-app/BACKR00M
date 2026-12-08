import AVFoundation
import XCTest
@testable import Backroom

final class SilenceTrimFormatTests: XCTestCase {
    private func scratch(_ ext: String) -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathExtension(ext)
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        return url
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
        try FLACFixture.file(silentFrames: 32, loudFrames: 22, comments: ["TITLE=Keep Me"]).write(to: url)
        let before = try await seconds(url)
        let trimmed = try await SilenceTrimmer.trim(url: url, headCut: 2.0, tailCut: 0)
        addTeardownBlock { try? FileManager.default.removeItem(at: trimmed) }
        let after = try await seconds(trimmed)
        XCTAssertEqual(before - after, 2.0, accuracy: 0.1)
        XCTAssertNotNil(try Data(contentsOf: trimmed).range(of: Data("TITLE=Keep Me".utf8)))
    }

    func testMp3IsTrimmedAndKeepsItsTags() async throws {
        let url = scratch("mp3")
        try mp3File(frames: 115, title: "Keep Me").write(to: url)
        let before = try await seconds(url)
        let trimmed = try await SilenceTrimmer.trim(url: url, headCut: 1.0, tailCut: 0.5)
        addTeardownBlock { try? FileManager.default.removeItem(at: trimmed) }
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
