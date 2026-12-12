import Foundation
import Testing
@testable import BackroomCore

struct LibraryListsTests {
    func song(_ id: String, _ title: String, artist: String = "A", album: String? = nil,
              disc: Int? = nil, track: Int? = nil, added: Double? = nil) -> MediaItem {
        MediaItem(id: id, title: title, artistName: artist, albumTitle: album, albumArtistName: nil, duration: nil,
                  artworkURL: nil, source: .createTrack(trackID: id), discNumber: disc, trackNumber: track,
                  dateAdded: added.map { Date(timeIntervalSince1970: $0) })
    }

    func ids(_ songs: [MediaItem], _ sort: LibrarySongSort, albums: [[String]] = []) -> [String] {
        LibraryLists.ordered(songs, sort: sort) { albums }.map(\.id)
    }

    @Test func sortChoice() {
        #expect(LibrarySongSort(raw: "artist") == .artist, "a saved sort reads back")
        #expect(LibrarySongSort(raw: "nonsense") == .recent, "an unknown saved sort opens on Recently Added")
        #expect(LibrarySongSort.allCases.map(\.label) == ["Recently Added", "Title", "Artist", "Album"], "menu words and order")
    }

    @Test func recentlyAdded() {
        let songs = [song("old", "B", added: 1), song("none", "A"), song("new", "C", added: 5), song("tie", "A", added: 5)]
        #expect(ids(songs, .recent) == ["tie", "new", "old", "none"], "newest first, same day by title, undated last")
    }

    @Test func byTitle() {
        let songs = [song("2", "song 10"), song("1", "Song 2"), song("3", "apple")]
        #expect(ids(songs, .title) == ["3", "1", "2"], "titles sort like Finder, numbers in order")
    }

    @Test func byAlbum() {
        let songs = [
            song("b2", "x", album: "Blonde", disc: 1, track: 2),
            song("b1", "y", album: "Blonde", disc: 1, track: 1),
            song("d2", "z", album: "Blonde", disc: 2, track: 1),
            song("a1", "w", album: "Aquemini", track: 9),
            song("other", "v", album: "Blonde", track: 1),
            song("loose", "u", album: "Blonde", disc: 1),
        ]
        let albums = [["a1"], ["b1", "b2", "d2", "loose"], ["other"]]
        #expect(ids(songs, .album, albums: albums) == ["a1", "b1", "b2", "loose", "d2", "other"],
                "album title, then the album's place, disc and track; no track number last")
    }

    @Test func byArtist() {
        let songs = [
            song("z", "a", artist: "Zed", album: "A"),
            song("b2", "b", artist: "Abba", album: "B", track: 2),
            song("b1", "c", artist: "Abba", album: "B", track: 1),
            song("a", "d", artist: "Abba", album: "A"),
        ]
        #expect(ids(songs, .artist, albums: [["a"], ["b1", "b2"], ["z"]]) == ["a", "b1", "b2", "z"],
                "artist A to Z, then album order")
    }

    @Test func albumsReadOnlyWhenNeeded() {
        var reads = 0
        _ = LibraryLists.ordered([song("1", "a")], sort: .recent) { reads += 1; return [] }
        _ = LibraryLists.ordered([song("1", "a")], sort: .title) { reads += 1; return [] }
        #expect(reads == 0, "recent and title never read the albums")
        _ = LibraryLists.ordered([song("1", "a")], sort: .album) { reads += 1; return [] }
        #expect(reads == 1, "album sort reads the albums once")
    }

    @Test func albumPlace() {
        #expect(LibraryLists.albumPlace([["a", "b"], [], ["b", "c"]]) == ["a": 0, "b": 0, "c": 2],
                "a song in two albums keeps the first; an empty album still takes its place")
    }

    @Test func songIDs() {
        let albums = ["x": ["1", "2"], "y": ["3"]]
        #expect(LibraryLists.songIDs(albumIDs: ["y", "gone", "x"]) { albums[$0] } == ["3", "1", "2"],
                "album order, a missing album adds nothing")
    }

    @Test func artistRows() {
        let rows = LibraryLists.artistRows(["b": [1, 2], "Abba": [3], "abc": [4], "z": [5, 6, 7]])
        #expect(rows.map(\.name) == ["z", "b", "Abba", "abc"], "most songs first, ties A to Z")
        #expect(rows.map(\.count) == [3, 2, 1, 1], "count is the number of songs")
        #expect(rows.first?.id == "z", "a row is known by its name")
    }

    @Test func recentAlbums() {
        let albums = [
            [song("o1", "a", added: 1), song("o2", "b", added: 2)],
            [song("u", "c")],
            [song("n1", "d", added: 9), song("n2", "e")],
            [],
            [song("t", "f", added: 2)],
        ]
        #expect(LibraryLists.newestFirst(albums) { $0 } == [2, 0, 4, 1, 3],
                "newest song added first; a tie keeps library order; an album with no dates or no songs goes last")
        #expect(LibraryLists.newestFirst([[MediaItem]]()) { $0 }.isEmpty, "no albums, no order")
    }
}
