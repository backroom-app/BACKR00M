import Foundation
import Testing
@testable import BackroomCore

struct LibraryPinsTests {
    private typealias ShelfEntry = LibraryHomeShelves.Entry<String>
    private func shelf(_ list: [(String, [String])]) -> [ShelfEntry] { list.map { ShelfEntry(key: $0.0, songs: $0.1, value: $0.0) } }
    private func header(_ answer: (header: LibraryHomeShelves.PlaylistsHeader, ids: [String])) -> [String] { [answer.header.rawValue] + answer.ids }
    private func ids(_ pins: [LibraryPin]) -> [String] { pins.map(\.id) }

    @Test func pinList() {
        let album = LibraryPin(kind: .album, key: "a1")
        let playlist = LibraryPin(kind: .playlist, key: "p1")
        let artist = LibraryPin(kind: .artist, key: "Lizzo: Live")

        var pins = LibraryPinList.pinning(album, in: [])
        pins = LibraryPinList.pinning(playlist, in: pins)
        pins = LibraryPinList.pinning(artist, in: pins)
        #expect(ids(pins) == ["album:a1", "playlist:p1", "artist:Lizzo: Live"], "pins keep pin order and mix kinds")
        #expect(ids(LibraryPinList.pinning(album, in: pins)) == ids(pins), "pinning twice keeps one")
        #expect(ids(LibraryPinList.decode(LibraryPinList.encode(pins))) == ids(pins), "saved list reads back, colons in names kept")
        #expect(ids(LibraryPinList.decode(["album:a1", "junk", "song:s1", "album:a1", "artist:"])) == ["album:a1"], "unknown, repeated and empty entries dropped")

        var full: [LibraryPin] = []
        for n in 1...10 { full = LibraryPinList.pinning(LibraryPin(kind: .album, key: "x\(n)"), in: full) }
        #expect(ids(full) == (1...8).map { "album:x\($0)" }, "at most 8 pins")
        #expect(!LibraryPinList.canPin(full), "canPin is false at 8")
        #expect(ids(LibraryPinList.decode((1...10).map { "album:y\($0)" })) == (1...8).map { "album:y\($0)" }, "saved list over 8 is cut to 8")

        #expect(ids(LibraryPinList.unpinning(playlist, in: pins)) == ["album:a1", "artist:Lizzo: Live"], "unpin removes only that one")
        #expect(ids(LibraryPinList.moving(artist, to: 0, in: pins)) == ["artist:Lizzo: Live", "album:a1", "playlist:p1"], "drag moves a pin")
        #expect(ids(LibraryPinList.moving(album, to: 99, in: pins)) == ["playlist:p1", "artist:Lizzo: Live", "album:a1"], "drag past the end lands last")
        #expect(ids(LibraryPinList.pinning(LibraryPin(kind: .album, key: "new"), in: pins, at: 1)) == ["album:a1", "album:new", "playlist:p1", "artist:Lizzo: Live"], "drop into a spot pins it there")
        #expect(ids(LibraryPinList.keeping(pins) { $0.kind != .playlist }) == ["album:a1", "artist:Lizzo: Live"], "pins whose item is gone are dropped")

        #expect(ids(LibraryPinList.dropping(["playlist:p9"], in: pins)) == ["album:a1", "playlist:p1", "artist:Lizzo: Live", "playlist:p9"], "a drop anywhere on the drop box pins it last")
        #expect(ids(LibraryPinList.dropping(["junk", "artist:Ye"], in: pins)) == ["album:a1", "playlist:p1", "artist:Lizzo: Live", "artist:Ye"], "a drop pins the first item it can read")
        #expect(ids(LibraryPinList.dropping(["album:a1"], in: pins)) == ids(pins), "dropping something already pinned changes nothing")
        #expect(ids(LibraryPinList.dropping(["album:more"], in: full)) == ids(full), "a drop on a full list changes nothing")
        #expect(ids(LibraryPinList.dropping(["song:s1"], in: pins)) == ids(pins), "a song drop changes nothing")
        #expect(ids(LibraryPinList.dropping(["album:b2"], in: pins)) == ids(pins) + ["album:b2"], "an album drop is pinned")
        #expect(ids(LibraryPinList.reordering(["artist:Lizzo: Live", "album:a1"], in: pins)) == ["artist:Lizzo: Live", "album:a1", "playlist:p1"], "reordering the shown pins keeps the hidden ones")
        #expect(ids(LibraryPinList.makingRoom(in: pins, shown: [album])) == ids(pins), "gone pins are kept while there is room")
        #expect(ids(LibraryPinList.pinning(LibraryPin(kind: .album, key: "z"), in: LibraryPinList.makingRoom(in: full, shown: Array(full.prefix(7))))) == (1...7).map { "album:x\($0)" } + ["album:z"], "a full list makes room by letting go of gone pins")

        let older = LibraryPinList.remembering(album, in: [])
        #expect(ids(LibraryPinList.remembering(playlist, in: older)) == ["playlist:p1", "album:a1"], "an unpinned item goes first in the history")
        #expect(ids(LibraryPinList.remembering(album, in: LibraryPinList.remembering(playlist, in: older))) == ["album:a1", "playlist:p1"], "unpinning one again moves it to the top, once")
        #expect(ids(LibraryPinList.earlier([album, playlist, artist], pins: [playlist])) == ["album:a1", "artist:Lizzo: Live"], "earlier lists only what is not pinned now")
        #expect([String(LibraryPinList.decodeHistory((1...80).map { "album:h\($0)" }).count)] == [String(LibraryPinList.historyLimit)], "the history keeps its newest 50")
        #expect(ids(LibraryPinList.decodeHistory(["album:a1", "junk", "album:a1"])) == ["album:a1"], "history reads back without junk or repeats")
    }

    @Test func homeShelfPicks() {
        var owner = LibraryHomeShelves(pins: [LibraryPin(kind: .artist, key: "Ye")], pinnedSongs: [["s1"]])
        #expect(owner.pick(shelf([("single", ["s1"])]), pinnedAs: .album, limit: 9) == [], "a single whose pinned artist already shows it is not repeated under Recently Added")
        #expect(owner.pick(shelf([("Ye", ["s1"])]), pinnedAs: .artist, limit: 9) == [], "a pinned artist is not repeated under Artists")
        #expect(owner.pick(shelf([("s1", ["s1"])]), pinnedAs: nil, limit: 12) == [], "the single's song is not repeated under Songs")

        var fresh = LibraryHomeShelves(pins: [], pinnedSongs: [])
        #expect(fresh.pick(shelf([("single", ["s1"])]), pinnedAs: .album, limit: 9) == ["single"], "a new single shows once, under Recently Added")
        #expect(fresh.pick(shelf([("Ye", ["s1"])]), pinnedAs: .artist, limit: 9) == [], "an artist whose only song is that single doesn't show it again")
        #expect(fresh.pick(shelf([("s1", ["s1"])]), pinnedAs: nil, limit: 12) == [], "the single's song doesn't show again under Songs")

        var big = LibraryHomeShelves(pins: [LibraryPin(kind: .album, key: "a1")], pinnedSongs: [["a1-1", "a1-2"]])
        #expect(big.pick(shelf([("a1", ["a1-1", "a1-2"]), ("a2", ["a2-1", "a2-2"]), ("a3", ["a3-1"])]), pinnedAs: .album, limit: 9) == ["a2", "a3"], "a pinned album is not repeated under Recently Added")
        #expect(big.pick(shelf([("Ye", ["a1-1", "a1-2", "a2-1", "a2-2"]), ("Lizzo", ["a3-1"]), ("SZA", ["x1", "x2"])]), pinnedAs: .artist, limit: 9) == ["Ye", "SZA"], "artists stay unless they are only something already shown")
        #expect(big.pick(shelf([("a2-1", ["a2-1"]), ("a2-2", ["a2-2"]), ("a3-1", ["a3-1"])]), pinnedAs: nil, limit: 12) == ["a2-1", "a2-2"], "songs of a shown album stay, a shown single's song goes")

        var filling = LibraryHomeShelves(pins: [LibraryPin(kind: .album, key: "x1")], pinnedSongs: [["x1"]])
        #expect(filling.pick(shelf((1...12).map { ("x\($0)", ["x\($0)"]) }), pinnedAs: .album, limit: 9) == (2...10).map { "x\($0)" }, "a shelf fills its places with what isn't shown yet")
    }

    @Test func playlistsHeaderAndHome() {
        let nothingPinned = LibraryHomeShelves(pins: [], pinnedSongs: [])
        #expect(header(nothingPinned.playlists([], limit: 9)) == ["add", LibraryHomeShelves.favorites], "no playlists: the header offers + and the shelf shows Favorites")
        #expect(header(nothingPinned.playlists(["p1", "p2"], limit: 9)) == ["seeAll", LibraryHomeShelves.favorites, "p1", "p2"], "Favorites comes first, then the playlists, with the arrow to see them all")
        #expect(header(nothingPinned.playlists(["p1", "p2", "p3"], limit: 3)) == ["seeAll", LibraryHomeShelves.favorites, "p1", "p2"], "Favorites takes one of the shelf's places")
        let playlistPinned = LibraryHomeShelves(pins: [LibraryPin(kind: .playlist, key: "p1")], pinnedSongs: [])
        #expect(header(playlistPinned.playlists(["p1", "p2"], limit: 9)) == ["seeAll", LibraryHomeShelves.favorites, "p2"], "a pinned playlist is not repeated under Playlists")
        #expect(header(playlistPinned.playlists(["p1"], limit: 9)) == ["seeAll", LibraryHomeShelves.favorites], "Playlists still shows Favorites when its only playlists are pinned")

        #expect(LibraryHomeShelves.home(recentlyAdded: 9).map(\.rawValue) == ["pinned", "playlists", "recentlyAdded"], "with fewer than 10 Recently Added, the home hides Artists and Songs")
        #expect(LibraryHomeShelves.home(recentlyAdded: 1).map(\.rawValue) == ["pinned", "playlists", "recentlyAdded"], "one single shows no Artists or Songs shelf")
        #expect(LibraryHomeShelves.home(recentlyAdded: 10).map(\.rawValue) == ["pinned", "playlists", "recentlyAdded", "artists", "songs"], "from 10 Recently Added on, Artists and Songs show too")
        #expect([String(LibraryHomeShelves.artistColumns), String(LibraryHomeShelves.artistItems)] == ["6", "36"], "Artists shows photos 6 across, 6 rows")
    }
}
