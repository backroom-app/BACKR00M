import Foundation
import Testing
@testable import BackroomCore

struct LyricSidecarTests {
    @Test func lyricSidecar() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let song = folder.appendingPathComponent("01 - Song.m4a")
        let lrc = folder.appendingPathComponent("01 - Song.lrc")
        let looked = "[00:01.00]a guess the app looked up"

        #expect(LyricSidecar.userText(for: song, type: "lrc", appExport: nil) == nil, "no lyrics file, nothing to read")
        try "[00:01.00]my own words".write(to: lrc, atomically: true, encoding: .utf8)
        #expect(LyricSidecar.userText(for: song, type: "lrc", appExport: nil) != nil, "a lyrics file you added is read")
        #expect(LyricSidecar.userText(for: song, type: "lrc", appExport: looked) != nil, "your own file still wins over the app's saved copy")
        try looked.write(to: lrc, atomically: true, encoding: .utf8)
        #expect(LyricSidecar.userText(for: song, type: "lrc", appExport: looked) == nil, "a copy the app wrote beside the song is not treated as your file")

        let own = "[00:01.00]my own words"
        try own.write(to: lrc, atomically: true, encoding: .utf8)
        let keptAfterShowing = LyricSidecar.keepsAppCopy(source: LyricSidecar.label) ? own : nil
        #expect(LyricSidecar.userText(for: song, type: "lrc", appExport: keptAfterShowing) != nil, "your own file is still read after the app has shown it once")
        #expect(LyricSidecar.keepsAppCopy(source: "Some module"), "looked-up lyrics are still saved inside the app")

        let fm = FileManager.default
        let music = folder.appendingPathComponent("Music", isDirectory: true)
        let album = music.appendingPathComponent("Album", isDirectory: true)
        let backup = music.appendingPathComponent("Lyrics/Old app copies", isDirectory: true)
        try fm.createDirectory(at: album, withIntermediateDirectories: true)
        func put(_ text: String, _ url: URL) throws { try text.write(to: url, atomically: true, encoding: .utf8) }
        func read(_ url: URL) -> String? { try? String(contentsOf: url, encoding: .utf8) }
        try put("audio", album.appendingPathComponent("02 - Other.m4a"))
        try put("beside a song", album.appendingPathComponent("02 - Other.lrc"))
        try put("song is gone", music.appendingPathComponent("Deleted.LRC"))
        #expect(LyricSidecar.hasAppCopy(beside: album.appendingPathComponent("02 - Other.m4a")), "a song with an old lyrics file is found")
        #expect(LyricSidecar.setAsideAll(in: music, into: backup) == 2, "every old lyrics file in the music folder is cleared")
        #expect(!LyricSidecar.hasAppCopy(beside: album.appendingPathComponent("02 - Other.m4a")), "nothing is left beside the song")
        #expect(read(backup.appendingPathComponent("Album/02 - Other.lrc")) == "beside a song", "a cleared file is moved aside, not deleted")
        #expect(read(backup.appendingPathComponent("Deleted.LRC")) == "song is gone", "a file whose song is gone is cleared too")
        #expect(read(album.appendingPathComponent("02 - Other.m4a")) == "audio", "songs are untouched")
        #expect(LyricSidecar.setAsideAll(in: music, into: backup) == 0, "files already moved aside are left alone")
    }
}
