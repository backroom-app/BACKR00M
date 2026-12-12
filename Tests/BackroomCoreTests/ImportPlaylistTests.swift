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
        let first = target.open()
        target.keep(song("a"))
        target.keep(song("b"))
        let saved = target.save()
        #expect(first.created)
        #expect(saved?.items.map(\.id) == ["a", "b"] && saved?.id == first.id,
                "the songs go to the id the playlist was created with")
        #expect(target.save() == nil, "songs saved once are handed back once")
    }

    @Test func openingAgainKeepsThePlaylistAfterAStop() {
        var target = ImportPlaylist()
        let made = target.open()
        target.keep(song("a"))
        _ = target.save()
        let again = target.open()
        target.keep(song("b"))
        let saved = target.save()
        #expect(made.created && !again.created && again.id == made.id)
        #expect(saved?.id == made.id && saved?.items.map(\.id) == ["b"], "songs found after Continue join the same playlist")
    }

    @Test func savingWithNothingFoundOrNoPlaylistAddsNothing() {
        var target = ImportPlaylist()
        target.keep(song("a"))
        #expect(target.save() == nil, "songs found before a playlist exists wait for it")
        let opened = target.open()
        let waited = target.save()
        #expect(waited?.id == opened.id && waited?.items.map(\.id) == ["a"])
        #expect(target.save() == nil, "an empty find adds nothing")
    }

    @Test func closingMakesTheNextListANewPlaylist() {
        var target = ImportPlaylist()
        let road = target.open()
        target.close()
        let night = target.open()
        #expect(road.created && night.created && road.id != night.id)
        target.keep(song("a"))
        target.reset()
        let after = target.open()
        target.keep(song("b"))
        #expect(after.created && after.id != night.id)
        #expect(target.save()?.items.map(\.id) == ["b"], "reset forgets the songs found before it")
    }

    private enum Step { case open(String), keep(String), save, close, reset }

    private enum Sent: Equatable {
        case created(Int, String)
        case added([String], Int)
    }

    private struct ClosureShape {
        var id: UUID?
        var found: [MediaItem] = []

        mutating func open(_ name: String, create: (UUID, String) -> Void) -> (id: UUID, created: Bool) {
            if let id { return (id, false) }
            let made = UUID()
            create(made, name)
            id = made
            return (made, true)
        }

        mutating func save(_ add: ([MediaItem], UUID) -> Void) {
            guard let id, !found.isEmpty else { return }
            add(found, id)
            found.removeAll()
        }
    }

    private func numbered(_ sent: [(String, [String], UUID)]) -> [Sent] {
        var seen: [UUID] = []
        return sent.map { kind, values, id in
            if !seen.contains(id) { seen.append(id) }
            let n = seen.firstIndex(of: id) ?? -1
            return kind == "create" ? .created(n, values.first ?? "") : .added(values, n)
        }
    }

    @Test func sendsWhatTheClosureShapeSent() {
        let steps: [Step] = [.keep("x"), .open("Road"), .keep("a"), .keep("b"), .save, .open("Road"), .keep("c"),
                             .save, .save, .close, .open("Night"), .save, .keep("d"), .close, .save, .open("Day"),
                             .save, .reset, .keep("e"), .open("Late"), .keep("f"), .save]
        var old = ClosureShape()
        var oldSent: [(String, [String], UUID)] = []
        var target = ImportPlaylist()
        var newSent: [(String, [String], UUID)] = []
        for step in steps {
            switch step {
            case .open(let name):
                _ = old.open(name) { oldSent.append(("create", [$1], $0)) }
                let opened = target.open()
                if opened.created { newSent.append(("create", [name], opened.id)) }
            case .keep(let id):
                old.found.append(song(id))
                target.keep(song(id))
            case .save:
                old.save { oldSent.append(("add", $0.map(\.id), $1)) }
                if let saved = target.save() { newSent.append(("add", saved.items.map(\.id), saved.id)) }
            case .close:
                old.id = nil
                target.close()
            case .reset:
                old.id = nil
                old.found = []
                target.reset()
            }
        }
        #expect(numbered(newSent) == numbered(oldSent), "the importer sends the same changes in the same order")
        #expect(numbered(newSent).count == 8)
    }
}
