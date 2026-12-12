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

    @Test func filePathAndLocalID() {
        #expect(SongKey.filePath("/var/mobile/a.mp3") == "/private/var/mobile/a.mp3", "a /var path is spelled with /private")
        #expect(SongKey.filePath("/private/var/mobile/a.mp3") == "/private/var/mobile/a.mp3", "a /private path stays")
        #expect(SongKey.filePath("/tmp/a.mp3") == "/tmp/a.mp3", "another path stays")
        #expect(SongKey.localID(path: "/var/mobile/a.mp3") == "local./private/var/mobile/a.mp3", "a file's id spells the folder one way")
    }

    @Test func rebasedKeepsRightIDs() {
        let docs = "/var/mobile/Containers/Data/Application/NEW/Documents"
        let live = "/private/var/mobile/Containers/Data/Application/NEW/Documents/Music/a.mp3"
        #expect(SongKey.rebased(path: live, id: "local." + live, documents: docs) == nil, "a row already in the live folder is left alone")
        let short = "/var/mobile/Containers/Data/Application/NEW/Documents/Music/a.mp3"
        let moved = SongKey.rebased(path: short, id: "local." + live, documents: docs)
        #expect(moved == SongKey.Place(path: live, id: "local." + live), "a /var spelling of the live folder keeps its id")
        let old = "/private/var/mobile/Containers/Data/Application/OLD/Documents/Music/a.mp3"
        let back = SongKey.rebased(path: old, id: "local." + old, documents: docs)
        #expect(back == SongKey.Place(path: live, id: "local." + live), "a row from an old install moves to the live folder with the live id")
        let other = SongKey.rebased(path: old, id: "module.x:1", documents: docs)
        #expect(other == SongKey.Place(path: live, id: "module.x:1"), "a downloaded streamed song keeps its own id")
        #expect(SongKey.rebased(path: "/tmp/a.mp3", id: "local./tmp/a.mp3", documents: docs) == nil, "a file outside an app folder is left alone")
    }
}
