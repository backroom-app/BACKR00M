import XCTest
@testable import Backroom

@MainActor
final class LyricFilesTests: XCTestCase {
    func testPinningLyricsNeverOverwritesTheUsersOwnLyricFile() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let audio = folder.appendingPathComponent("Song.m4a")
        let own = folder.appendingPathComponent("Song.lrc")
        let mine = "[00:01.00]My own words"
        try mine.write(to: own, atomically: true, encoding: .utf8)
        let track = MediaItem(id: "test.lyric-files.\(UUID().uuidString)", title: "Song", artistName: "Queen",
                              albumTitle: nil, albumArtistName: nil, duration: 200, artworkURL: nil,
                              source: .localFile(fileURL: audio), discNumber: 1, trackNumber: 1, genre: nil, year: nil)
        let picked = Lyrics(lines: [LyricLine(time: 1, text: "Words the app found")])
        LyricsService.setLyricOverride(picked, for: track)
        defer { LyricsService.setLyricOverride(nil, for: track) }
        XCTAssertEqual(try String(contentsOf: own, encoding: .utf8), mine)
    }
}
