import Foundation
import Testing
@testable import BackroomCore

struct SongCoverTests {
    let folder = URL(fileURLWithPath: "/var/mobile/Documents/Artwork")
    let old = URL(fileURLWithPath: "/var/mobile/OldContainer/Documents/Artwork/A1.jpg")
    let apple = URL(string: "https://is1-ssl.mzstatic.com/image/thumb/Music/v4/aa/1.jpg/1400x1400bb.jpg")!

    func song(_ art: URL?, id: String = "local./a.mp3") -> MediaItem {
        MediaItem(id: id, title: "Song", artistName: "Artist", albumTitle: "Album", albumArtistName: nil,
                  duration: 200, artworkURL: art, source: .localFile(fileURL: URL(fileURLWithPath: "/a.mp3")))
    }

    @Test func order() {
        let own = folder.appendingPathComponent("own.jpg")
        let chosen = folder.appendingPathComponent("chosen.jpg")
        let saved = folder.appendingPathComponent("apple.jpg")
        let all: (URL) -> Bool = { _ in true }
        #expect(SongCover.pick(.init(own: own, chosen: chosen, savedApple: saved, artworkFolder: folder), exists: all)
                == .file(chosen, waiting: false), "a cover the user chose beats every other")
        #expect(SongCover.pick(.init(own: apple, savedApple: saved, artworkFolder: folder), exists: all)
                == .file(saved, waiting: false), "the saved Apple cover beats its web address")
        #expect(SongCover.pick(.init(own: own, artworkFolder: folder), exists: all) == .file(own, waiting: false),
                "a song with only its own cover shows it")
        #expect(SongCover.pick(.init(own: apple, artworkFolder: folder), exists: all) == .remote(apple),
                "a web cover is shown from the web")
        #expect(SongCover.pick(.init(own: nil, artworkFolder: folder), exists: all) == .none, "no cover anywhere shows none")
    }

    @Test func goneFilesFallThrough() {
        let own = folder.appendingPathComponent("own.jpg")
        let chosen = folder.appendingPathComponent("chosen.jpg")
        let saved = folder.appendingPathComponent("apple.jpg")
        let onlyOwn: (URL) -> Bool = { $0 == own }
        #expect(SongCover.pick(.init(own: own, chosen: chosen, savedApple: saved, artworkFolder: folder), exists: onlyOwn)
                == .file(own, waiting: false), "a chosen or saved cover whose file is gone never blanks the song's own")
        #expect(SongCover.pick(.init(own: own, artworkFolder: folder), exists: { _ in false }) == .file(own, waiting: true),
                "a cover file not written yet is still the answer, marked as waiting so the screen looks again")
        #expect(SongCover.pick(.init(own: own, artworkFolder: folder), exists: { _ in false }).isWaiting,
                "waiting is readable from the answer")
    }

    @Test func goneAudioDims() {
        let own = folder.appendingPathComponent("own.jpg")
        let gone = SongCover.pick(.init(own: own, artworkFolder: folder, audioGone: true), exists: { _ in true })
        #expect(gone.url == own, "a song whose audio file is gone keeps its cover, so it is still recognized")
        #expect(gone.dimmed, "a song whose audio file is gone shows its cover dimmed (owner, Dec 12)")
        #expect(!SongCover.pick(.init(own: own, artworkFolder: folder), exists: { _ in true }).dimmed,
                "a song that can play is never dimmed")
        #expect(SongCover.pick(.init(own: nil, artworkFolder: folder, audioGone: true), exists: { _ in true }) == .none,
                "a gone song with no cover shows the same empty cover as any other")
    }

    @Test func knownCover() {
        let own = folder.appendingPathComponent("own.jpg")
        #expect(SongCover.known(own, audioGone: false) == .file(own, waiting: false), "a known cover file is shown as a file")
        #expect(SongCover.known(apple, audioGone: false) == .remote(apple), "a known web cover is shown from the web")
        #expect(SongCover.known(own, audioGone: true).dimmed, "the player's song whose audio file is gone keeps its cover, dimmed")
        #expect(SongCover.known(own, audioGone: true).url == own, "the dimmed cover is the song's own")
        #expect(SongCover.known(nil, audioGone: true) == .none, "no cover stays the plain empty cover, never dimmed")
    }

    @Test func movedContainer() {
        let live = folder.appendingPathComponent("A1.jpg")
        let liveOnly: (URL) -> Bool = { $0 == live }
        #expect(SongCover.rebased(old, folder: folder, exists: liveOnly) == live,
                "a cover saved under an older app folder is found in today's artwork folder")
        #expect(SongCover.pick(.init(own: old, artworkFolder: folder), exists: liveOnly) == .file(live, waiting: false),
                "the picked cover is the moved file")
        #expect(SongCover.rebased(old, folder: folder, exists: { _ in false }) == old,
                "a cover found nowhere keeps its address")
        let private_ = URL(fileURLWithPath: "/private/var/mobile/Documents/Artwork/B.jpg")
        var asked = 0
        #expect(SongCover.rebased(private_, folder: folder, exists: { _ in asked += 1; return false }) == private_,
                "/private/var and /var are the same artwork folder")
        #expect(asked == 0, "a file directly in the artwork folder needs no disk check")
        #expect(SongCover.rebased(apple, folder: folder, exists: { _ in false }) == apple, "web addresses are kept as they are")
    }

    @Test func sameAsDiskWalk() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let art = root.appendingPathComponent("Documents/Artwork").path
        let base = root.path
        try FileManager.default.createDirectory(atPath: art + "/Sub", withIntermediateDirectories: true)
        try FileManager.default.createDirectory(atPath: base + "/Old/Artwork", withIntermediateDirectories: true)
        for file in ["/Documents/Artwork/here.jpg", "/Documents/Artwork/moved.jpg", "/Documents/Artwork/Sub/deep.jpg", "/Old/Artwork/kept.jpg"] {
            _ = FileManager.default.createFile(atPath: base + file, contents: Data([1]))
        }
        let live = URL(fileURLWithPath: art, isDirectory: true)
        let exists: (URL) -> Bool = { FileManager.default.fileExists(atPath: $0.path) }
        func walk(_ url: URL?) -> URL? {
            guard let url else { return nil }
            guard url.isFileURL else { return url }
            if exists(url) { return url }
            let name = url.lastPathComponent
            guard !name.isEmpty else { return nil }
            let moved = live.appendingPathComponent(name)
            return exists(moved) ? moved : url
        }
        let covers: [URL?] = [
            nil, URL(string: "https://example.com/a.jpg"),
            URL(fileURLWithPath: art + "/here.jpg"), URL(fileURLWithPath: art + "/gone.jpg"),
            URL(fileURLWithPath: art + "/Sub/deep.jpg"), URL(fileURLWithPath: art + "/Sub/here.jpg"),
            URL(fileURLWithPath: art + "/./here.jpg"), URL(fileURLWithPath: base + "/Old/Artwork/kept.jpg"),
            URL(fileURLWithPath: base + "/Old/Artwork/moved.jpg"), URL(fileURLWithPath: base + "/Old/Artwork/missing.jpg"),
            URL(fileURLWithPath: "/"), URL(fileURLWithPath: art),
        ]
        for cover in covers {
            #expect(SongCover.rebased(cover, folder: live, exists: exists) == walk(cover),
                    "the rule finds the same cover as checking the disk for \(String(describing: cover))")
        }
    }

    @Test func pictureIdentity() {
        let small = URL(string: "https://is1-ssl.mzstatic.com/image/thumb/Music/v4/aa/1.jpg/100x100bb.jpg")!
        let other = URL(string: "https://is1-ssl.mzstatic.com/image/thumb/Music/v4/bb/2.jpg/100x100bb.jpg")!
        let shown = SongCover.Shown.remote(apple)
        #expect(shown.picture == PictureAddress.same(apple), "a web cover is one picture at every size")
        #expect(SongCover.isCurrent(small, for: shown), "a late answer at another size of the same cover is kept")
        #expect(!SongCover.isCurrent(other, for: shown), "a late answer for another song's cover is dropped")
        #expect(!SongCover.isCurrent(small, for: .none), "a late answer after the song lost its cover is dropped")
        let file = folder.appendingPathComponent("own.jpg")
        #expect(SongCover.isCurrent(file, for: .file(file, waiting: false)), "a file answer for the shown file is kept")
        #expect(!SongCover.isCurrent(folder.appendingPathComponent("x.jpg"), for: .file(file, waiting: false)),
                "a file answer for a replaced cover is dropped")
        #expect(SongCover.Shown.none.url == nil && SongCover.Shown.remote(apple).url == apple, "the shown address is readable")
    }

    @Test func listCover() {
        let a = folder.appendingPathComponent("a.jpg")
        let b = folder.appendingPathComponent("b.jpg")
        #expect(SongCover.listCover([song(nil), song(a), song(b)]) == a,
                "a list whose first song has no cover shows the first song that has one (Favorites and Playlists agree)")
        #expect(SongCover.listCover([song(b), song(a)]) == b, "the first song's cover leads")
        #expect(SongCover.listCover([song(nil)]) == nil && SongCover.listCover([]) == nil, "a list with no covers shows none")
    }

    @Test func fileTag() {
        let small = URL(string: "https://is1-ssl.mzstatic.com/image/thumb/Music/v4/aa/1.jpg/100x100bb.jpg")!
        let other = URL(string: "https://is1-ssl.mzstatic.com/image/thumb/Music/v4/bb/2.jpg/1400x1400bb.jpg")!
        #expect(SongCover.tag(small) == SongCover.tag(apple), "one cover at two sizes makes one saved still")
        #expect(SongCover.tag(other) != SongCover.tag(apple), "a changed cover makes a new saved still, never the old one")
        #expect(SongCover.tag(folder.appendingPathComponent("a.jpg")) == SongCover.tag(old.deletingLastPathComponent().appendingPathComponent("a.jpg")),
                "a cover file keeps its tag when the app folder moves")
        #expect(SongCover.tag(folder.appendingPathComponent("a.jpg")) != SongCover.tag(folder.appendingPathComponent("b.jpg")),
                "another cover file is another tag")
        #expect(SongCover.tag(nil) == "none", "no cover has its own tag")
        #expect(SongCover.tag(apple).allSatisfy { $0.isLetter || $0.isNumber }, "a tag is safe in a file name")
    }

    @Test func playerCopyFollowsLibrary() {
        let before = folder.appendingPathComponent("before.jpg")
        let after = folder.appendingPathComponent("after.jpg")
        let held = song(before)
        let library = [held.id: song(after)]
        #expect(SongCover.latest(held, in: { library[$0] }).artworkURL == after,
                "a cover changed in the library reaches a copy held by the player")
        #expect(SongCover.latest(held, in: { _ in nil }).artworkURL == before,
                "a song no longer in the library keeps the cover it had")
        #expect(SongCover.latest(held, in: { library[$0] }).title == held.title, "only the cover is taken from the library copy")
    }

    @Test func mosaicShowsEachAlbumOnce() {
        func track(_ id: String, album: String?, art: URL?) -> MediaItem {
            MediaItem(id: id, title: id, artistName: "Artist", albumTitle: album, albumArtistName: nil,
                      duration: 200, artworkURL: art, source: .localFile(fileURL: URL(fileURLWithPath: "/\(id).mp3")))
        }
        let a1 = track("a1", album: "Blue", art: folder.appendingPathComponent("a1.jpg"))
        let a2 = track("a2", album: "Blue", art: folder.appendingPathComponent("a2.jpg"))
        let b1 = track("b1", album: "Green", art: apple)
        let b2 = track("b2", album: "Other Green", art: URL(string: "https://is1-ssl.mzstatic.com/image/thumb/Music/v4/aa/1.jpg/600x600bb.jpg")!)
        let none = track("n", album: "Red", art: nil)
        let c = track("c", album: "Red", art: folder.appendingPathComponent("c.jpg"))
        let d = track("d", album: nil, art: folder.appendingPathComponent("d.jpg"))
        let e = track("e", album: "", art: folder.appendingPathComponent("d.jpg"))
        let f = track("f", album: "Pink", art: folder.appendingPathComponent("f.jpg"))
        let g = track("g", album: "Gold", art: folder.appendingPathComponent("g.jpg"))
        let picked = SongCover.mosaic([a1, a2, b1, b2, none, c, d, e, f, g]).map(\.id)
        #expect(picked == ["a1", "b1", "c", "d"],
                "two songs of one album with their own cover files show the album once, two sizes of one Apple cover show once, songs with no cover are skipped, and four is the most")
        #expect(SongCover.mosaic([a1, a2]).map(\.id) == ["a1"], "a list from one album is one cover, never the same art twice")
        #expect(SongCover.mosaic([]).isEmpty, "an empty list has no covers")
    }
}
