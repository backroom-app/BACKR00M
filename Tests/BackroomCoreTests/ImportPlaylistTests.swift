import Foundation
import Testing
@testable import BackroomCore

struct ImportPlaylistTests {
    private func song(_ id: String) -> MediaItem {
        MediaItem(id: id, title: id, artistName: "A", albumTitle: nil, albumArtistName: nil, duration: 1,
                  artworkURL: nil, source: .localFile(fileURL: URL(fileURLWithPath: "/\(id).mp3")))
    }

    @Test func songsAreAddedToThePlaylistThatWasCreated() {
        var target = ImportPlaylist()
        var created: [(UUID, String)] = []
        var added: [([String], UUID)] = []
        var minted: [UUID] = []
        let first = target.open("Road", making: { let id = UUID(); minted.append(id); return id },
                                create: { created.append(($0, $1)) })
        target.keep(song("a"))
        target.keep(song("b"))
        target.save { added.append(($0.map(\.id), $1)) }
        #expect(first.created && minted.count == 1 && first.id == minted.first)
        #expect(created.count == 1 && created.first?.0 == first.id && created.first?.1 == "Road")
        #expect(added.count == 1 && added.first?.0 == ["a", "b"] && added.first?.1 == created.first?.0,
                "the songs go to the id the playlist was created with")
        #expect(target.found.isEmpty)
    }

    @Test func openingAgainKeepsThePlaylistAfterAStop() {
        var target = ImportPlaylist()
        var creates = 0
        let made = UUID()
        _ = target.open("Road", making: { made }, create: { _, _ in creates += 1 })
        target.keep(song("a"))
        target.save { _, _ in }
        let again = target.open("Road", making: { UUID() }, create: { _, _ in creates += 1 })
        target.keep(song("b"))
        var added: [UUID] = []
        target.save { added.append($1) }
        #expect(creates == 1 && !again.created && again.id == made)
        #expect(added == [made], "songs found after Continue join the same playlist")
    }

    @Test func savingWithNothingFoundOrNoPlaylistAddsNothing() {
        var target = ImportPlaylist()
        var adds = 0
        target.keep(song("a"))
        target.save { _, _ in adds += 1 }
        #expect(adds == 0 && target.found.map(\.id) == ["a"], "songs found before a playlist exists wait for it")
        _ = target.open("Road", create: { _, _ in })
        target.save { _, _ in adds += 1 }
        target.save { _, _ in adds += 1 }
        #expect(adds == 1, "an empty find adds nothing")
    }

    @Test func closingMakesTheNextListANewPlaylist() {
        var target = ImportPlaylist()
        var ids: [UUID] = []
        _ = target.open("Road", create: { id, _ in ids.append(id) })
        target.close()
        _ = target.open("Night", create: { id, _ in ids.append(id) })
        #expect(ids.count == 2 && ids[0] != ids[1])
        target.keep(song("a"))
        target.reset()
        #expect(target.id == nil && target.found.isEmpty)
    }
}
