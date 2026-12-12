import Foundation
import Testing
@testable import BackroomCore

struct SearchLeadTests {
    struct Row: Equatable {
        let kind: String
        let id: String
        let title: String
    }

    func lead(_ items: [Row], artist: Row? = nil, albums: [Row] = [], query: String) -> [Row] {
        SearchLead.lead(items, artist: artist, albums: albums, query: query,
                        kind: \.kind, title: \.title, id: \.id)
    }

    let kanyeSongArtists = ["Chance the Rapper", "Kanye West", "Kanye West", "T-Pain",
                            "Rihanna and Kanye West and Paul McCartney", "Kanye West"]

    let atakeSongs: [(artist: String, album: String)] = [
        ("Eternal Atake", "Never Needed You"),
        ("AcquiredTaste", "Eternal Atake - Single"),
        ("Vlex Beatz", "Eternal Atake - Single"),
        ("trespeace", "Does Trespeace Make Beats? Vol. I"),
        ("Lil Uzi Vert", "Eternal Atake 2"),
        ("Lil Uzi Vert", "Eternal Atake 2"),
        ("Lil Uzi Vert", "Eternal Atake 2"),
        ("LeezyTheTrapper", "Eternal Atake - Single"),
    ]

    @Test func exactArtistComesFromTheSongs() {
        #expect(SearchLead.artistName(songArtists: kanyeSongArtists, query: "kanye west") == "Kanye West")
        #expect(SearchLead.artistName(songArtists: kanyeSongArtists, query: "  KANYE   west ") == "Kanye West")
        #expect(SearchLead.artistName(songArtists: kanyeSongArtists, query: "kanye") == nil)
        #expect(SearchLead.artistName(songArtists: ["Chance the Rapper"], query: "kanye west") == nil)
    }

    @Test func exactArtistLeadsWhenTheListHasNoArtist() {
        let songs = [Row(kind: "song", id: "6842658450", title: "All We Got")]
        let artist = Row(kind: "artist", id: "2715720", title: "Kanye West")
        #expect(lead(songs, artist: artist, query: "kanye west") == [artist] + songs)
    }

    @Test func storeArtistsAreKept() {
        let uzi = Row(kind: "artist", id: "940710524", title: "Lil Uzi Vert")
        let items = [Row(kind: "album", id: "1502707380", title: "Eternal Atake (Deluxe) - LUV vs. The World 2"), uzi]
        let other = Row(kind: "artist", id: "1487173810", title: "Eternal Atake")
        #expect(lead(items, artist: other, query: "eternal atake") == items)
    }

    @Test func storeShelfAlbumsAreRead() {
        let pages: [[String: Any]] = [["sections": [
            ["id": "top-search-section - top", "items": [
                ["title": "Eternal Atake 2", "contentDescriptor": ["kind": "album", "identifiers": ["storeAdamID": "1775850265"]]],
            ]],
            ["id": "square-section - album", "items": [
                ["titleLinks": [["title": "Eternal Atake (Deluxe) - LUV vs. The World 2"]],
                 "subtitleLinks": [["title": "Lil Uzi Vert"]],
                 "contentDescriptor": ["kind": "album", "identifiers": ["storeAdamID": "1502707380"],
                                       "url": "https://music.apple.com/us/album/eternal-atake-deluxe-luv-vs-the-world-2/1502707380"]],
                ["titleLinks": [["title": "Eternal Atake"]],
                 "subtitleLinks": [["title": "Lil Uzi Vert"]],
                 "showExplicitBadge": true,
                 "contentDescriptor": ["kind": "album", "identifiers": ["storeAdamID": "1501843464"],
                                       "url": "https://music.apple.com/us/album/eternal-atake/1501843464"]],
                ["titleLinks": [["title": "No id"]], "contentDescriptor": ["kind": "album"]],
            ]],
            ["id": "square-section - playlist", "items": [
                ["titleLinks": [["title": "Eternal Atake Mix"]],
                 "contentDescriptor": ["kind": "playlist", "identifiers": ["storeAdamID": "pl.a3451d5499394a14b735b45a631b50aa"]]],
            ]],
        ]]]
        let shelf = SearchLead.shelfAlbums(pages: pages)
        #expect(shelf.map(\.id) == ["1502707380", "1501843464"])
        #expect(shelf.map(\.title) == ["Eternal Atake (Deluxe) - LUV vs. The World 2", "Eternal Atake"])
        #expect(shelf.map(\.artist) == ["Lil Uzi Vert", "Lil Uzi Vert"])
        #expect(shelf.map(\.isExplicit) == [false, true])
        #expect(shelf.last?.url?.absoluteString == "https://music.apple.com/us/album/eternal-atake/1501843464")
    }

    @Test func exactAlbumLeadsTheAlbums() {
        let items = [
            Row(kind: "album", id: "1502707380", title: "Eternal Atake (Deluxe) - LUV vs. The World 2"),
            Row(kind: "artist", id: "940710524", title: "Lil Uzi Vert"),
            Row(kind: "song", id: "1501843466", title: "Baby Pluto"),
            Row(kind: "album", id: "1775850265", title: "Eternal Atake 2"),
        ]
        let shelf = [
            Row(kind: "album", id: "1502707380", title: "Eternal Atake (Deluxe) - LUV vs. The World 2"),
            Row(kind: "album", id: "1502781596", title: "Eternal Atake - Single"),
            Row(kind: "album", id: "1501843464", title: "Eternal Atake"),
        ]
        let led = lead(items, albums: shelf, query: "Eternal Atake")
        #expect(led == [shelf[2]] + items)
    }

    @Test func exactAlbumAlreadyShownStays() {
        let items = [
            Row(kind: "album", id: "1775850265", title: "Eternal Atake 2"),
            Row(kind: "album", id: "1501843464", title: "Eternal Atake"),
        ]
        let shelf = [Row(kind: "album", id: "9", title: "Eternal Atake")]
        #expect(lead(items, albums: shelf, query: "eternal atake") == items)
    }

    @Test func exactAlbumFollowsTheArtistWhenNoAlbumIsListed() {
        let artist = Row(kind: "artist", id: "1487173810", title: "Eternal Atake")
        let album = Row(kind: "album", id: "1501843464", title: "Eternal Atake")
        let led = lead([], artist: artist, albums: [Row(kind: "album", id: "1777321168", title: "Eternal Atake 2"), album],
                       query: "eternal atake")
        #expect(led == [artist, album])
    }

    @Test func albumLookupOnlyWhenNoAlbumHasTheTitle() {
        #expect(SearchLead.needsAlbum(titles: ["Eternal Atake 2", "Eternal Atake - Single"], query: "eternal atake"))
        #expect(!SearchLead.needsAlbum(titles: ["Eternal Atake 2", "ETERNAL ATAKE"], query: "eternal atake"))
    }

    @Test func albumLookupAsksTheArtistWithTheMostMatchingSongs() {
        #expect(SearchLead.albumArtist(songs: atakeSongs, query: "eternal atake") == "Lil Uzi Vert")
        #expect(SearchLead.albumArtist(songs: atakeSongs, query: "kanye west") == nil)
        #expect(SearchLead.albumArtist(songs: [("AcquiredTaste", "Eternal Atake - Single"), ("Vlex Beatz", "Eternal Atake - Single")],
                                       query: "eternal atake") == "AcquiredTaste")
        #expect(SearchLead.albumArtist(songs: [("Someone", "Eternal Atakes")], query: "eternal atake") == nil)
    }
}
