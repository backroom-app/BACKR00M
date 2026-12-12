import Foundation
import Testing
@testable import BackroomCore

struct SongKeyTests {
    @Test func canonicalPath() {
        #expect(SongKey.canonicalPath("/var/mobile/Containers/Data/Application/A1/Documents/Q/01.mp3") == "Documents/Q/01.mp3", "a file in the app's folder is keyed from inside that folder")
        #expect(SongKey.canonicalPath("/private/var/mobile/Containers/Data/Application/B2/Documents/Q/01.mp3") == "Documents/Q/01.mp3", "the same file after a reinstall or under /private keeps its key")
        #expect(SongKey.canonicalPath("/var/mobile/Music/a.m4a") == "/private/var/mobile/Music/a.m4a", "a /var path outside the app folder is spelled with /private")
        #expect(SongKey.canonicalPath("/private/var/mobile/Music/a.m4a") == "/private/var/mobile/Music/a.m4a", "a /private path outside the app folder stays as it is")
        #expect(SongKey.canonicalPath("/tmp/x.mp3") == "/tmp/x.mp3", "another absolute path stays as it is")
        #expect(SongKey.canonicalPath("Documents/Q/01.mp3") == "Documents/Q/01.mp3", "a key that is not a path stays as it is")
        #expect(SongKey.canonicalPath("/var/mobile/Containers/Data/Application/A1") == "/private/var/mobile/Containers/Data/Application/A1", "a container folder with nothing inside it is kept whole")
    }

    @Test func stable() {
        let first = "local./var/mobile/Containers/Data/Application/A/Documents/Q/01.mp3"
        let second = "local./private/var/mobile/Containers/Data/Application/B/Documents/Q/01.mp3"
        #expect(SongKey.stable(first) == "local.Documents/Q/01.mp3", "a library song's id is keyed by its place in the app folder")
        #expect(SongKey.stable(first) == SongKey.stable(second), "two spellings of one file are one song")
        #expect(SongKey.stable("module.tidal:123") == "module.tidal:123", "a streamed song keeps its id")
        #expect(SongKey.stable("catalog./var/x") == "catalog./var/x", "only library ids are rewritten")
        #expect(SongKey.stable("local.Documents/Q/01.mp3") == "local.Documents/Q/01.mp3", "a key already stable stays the same")
    }

    @Test func overrideKeyOfID() {
        #expect(SongKey.overrideKey(songID: "local./var/mobile/Containers/Data/Application/A/Documents/Q/01.mp3") == "Documents/Q/01.mp3",
                "a library song's tag edits are keyed by its place in the app folder, as its file path is")
        #expect(SongKey.overrideKey(songID: "local./var/mobile/Music/a.m4a") == "/private/var/mobile/Music/a.m4a",
                "a file outside the app folder is keyed by its /private path")
        #expect(SongKey.overrideKey(songID: "module.tidal:123") == "module.tidal:123", "a streamed song's edits are keyed by its id")
    }
}
