import AVFoundation
import XCTest
@testable import Backroom

@MainActor
final class AlbumQualityFileTests: XCTestCase {
    private func wav(rate: Double, bits: Int) throws -> MediaItem {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let url = folder.appendingPathComponent("tone.wav")
        let settings: [String: Any] = [
            AVFormatIDKey: kAudioFormatLinearPCM, AVSampleRateKey: rate, AVNumberOfChannelsKey: 2,
            AVLinearPCMBitDepthKey: bits, AVLinearPCMIsFloatKey: false, AVLinearPCMIsBigEndianKey: false,
        ]
        let format = try XCTUnwrap(AVAudioFormat(standardFormatWithSampleRate: rate, channels: 2))
        let buffer = try XCTUnwrap(AVAudioPCMBuffer(pcmFormat: format, frameCapacity: 4_410))
        buffer.frameLength = 4_410
        try AVAudioFile(forWriting: url, settings: settings).write(from: buffer)
        return MediaItem(id: "local.\(url.path)", title: "Tone", artistName: "A", albumTitle: "Al",
                         albumArtistName: nil, duration: 0.1, artworkURL: nil, source: .localFile(fileURL: url))
    }

    func testTwentyFourBitAt44kHzIsLossless() async throws {
        let quality = await AlbumQualityScanner.scan([try wav(rate: 44_100, bits: 24)], albumID: UUID().uuidString)
        XCTAssertEqual(quality?.label, "Lossless")
    }

    func testTwentyFourBitAt48kHzIsLossless() async throws {
        let quality = await AlbumQualityScanner.scan([try wav(rate: 48_000, bits: 24)], albumID: UUID().uuidString)
        XCTAssertEqual(quality?.label, "Lossless")
    }

    func testAbove48kHzIsHiRes() async throws {
        let quality = await AlbumQualityScanner.scan([try wav(rate: 96_000, bits: 24)], albumID: UUID().uuidString)
        XCTAssertEqual(quality?.label, "Hi-Res Lossless")
    }

    func testQualityRowsFollowSongTitleEdits() async throws {
        let song = try wav(rate: 44_100, bits: 16)
        let album = UUID().uuidString
        _ = await AlbumQualityScanner.scan([song], albumID: album)
        var renamed = song
        renamed.title = "Renamed"
        let quality = await AlbumQualityScanner.scan([renamed], albumID: album)
        XCTAssertEqual(quality?.rows.map(\.title), ["Renamed"])
        XCTAssertEqual(AlbumQualityScanner.cached([renamed])?.rows.map(\.title), ["Renamed"])
    }

    func testPreloadOfAnAlbumWithNothingSavedStartsNoLoad() async throws {
        func misses() -> Int { CacheBook.rows.filter { $0.name == "AlbumQuality" }.map(\.misses).reduce(0, +) }
        let song = try wav(rate: 44_100, bits: 16)
        _ = AlbumQualityScanner.cached([song])
        let before = misses()
        await AlbumQualityScanner.preload([[song]])
        XCTAssertEqual(misses(), before)
        XCTAssertNil(AlbumQualityScanner.cached([song]))
    }

    func testFlacShowsItsBitDepth() async throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let url = folder.appendingPathComponent("tone.flac")
        try FLACFixture.file(silentFrames: 4, loudFrames: 20, comments: []).write(to: url)
        let song = MediaItem(id: "local.\(url.path)", title: "Tone", artistName: "A", albumTitle: "Al",
                             albumArtistName: nil, duration: 2, artworkURL: nil, source: .localFile(fileURL: url))
        let quality = await AlbumQualityScanner.scan([song], albumID: UUID().uuidString)
        XCTAssertEqual(quality?.rows.first?.detail, "FLAC · 44.1 kHz · 16-bit")
    }
}
