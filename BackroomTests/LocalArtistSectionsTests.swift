import XCTest
@testable import Backroom

final class LocalArtistSectionsTests: XCTestCase {

    private func song(_ id: String, _ title: String, artist: String, album: String?, albumArtist: String? = nil,
                      track: Int? = nil, genre: String? = nil, year: Int? = nil) -> MediaItem {
        MediaItem(id: id, title: title, artistName: artist, albumTitle: album, albumArtistName: albumArtist,
                  duration: 180, artworkURL: nil,
                  source: .localFile(fileURL: URL(fileURLWithPath: "/tmp/\(id).m4a")),
                  trackNumber: track, genre: genre, year: year)
    }

    private lazy var intro = song("a1", "Intro", artist: "Artist", album: "Debut", track: 2, year: 2001)
    private lazy var opener = song("a2", "Opener", artist: "ARTIST", album: "Debut", track: 1, genre: "Rock", year: 2001)
    private lazy var later = song("a3", "Later Song", artist: "Artist", album: " Second ", year: 1999)
    private lazy var loose = song("a4", "Loose", artist: "Artist", album: nil)
    private lazy var feature = song("a5", "Feature", artist: "Artist", album: "Comp", albumArtist: "Various Artists")
    private lazy var otherDebut = song("b1", "Not Mine", artist: "Other", album: "Debut")
    private lazy var otherSecond = song("b2", "Also Not Mine", artist: "Other", album: "Second")

    private var albums: [LocalAlbum] {
        [LocalAlbum(id: "other-second", title: "Second", artistName: "Other", artworkURL: nil, tracks: [otherSecond]),
         LocalAlbum(id: "second", title: "Second", artistName: "Guest Host", artworkURL: nil, tracks: [later]),
         LocalAlbum(id: "debut", title: "Debut", artistName: "Artist", artworkURL: nil, tracks: [intro, opener]),
         LocalAlbum(id: "other-debut", title: "Debut", artistName: "Other", artworkURL: nil, tracks: [otherDebut]),
         LocalAlbum(id: "loose", title: "Unknown Album", artistName: "Artist", artworkURL: nil, tracks: [loose]),
         LocalAlbum(id: "comp", title: "Comp", artistName: "Various Artists", artworkURL: nil, tracks: [feature])]
    }

    private func build(_ artist: String = "Artist") -> LocalArtistSections {
        let lookup = LibraryArtistLookup(albums: albums) { $0 }
        return LocalArtistSections.build(artist: artist, found: lookup.songs(creditedTo: artist, index: lookup.matchIndex()), version: 7)
    }

    func testArtistTracksKeepLibraryOrderAndSkipOtherArtists() {
        XCTAssertEqual(build().tracks.map(\.id), ["a3", "a1", "a2", "a4", "a5"])
        XCTAssertEqual(build("  artist ").tracks.map(\.id), ["a3", "a1", "a2", "a4", "a5"])
    }

    func testLookupDropsTracksTheLibraryNoLongerHas() {
        let lookup = LibraryArtistLookup(albums: albums) { $0.id == "a1" ? nil : $0 }
        let built = LocalArtistSections.build(artist: "Artist", found: lookup.songs(creditedTo: "Artist", index: lookup.matchIndex()), version: 7)
        XCTAssertEqual(built.tracks.map(\.id), ["a3", "a2", "a4", "a5"])
        XCTAssertEqual(lookup.songs(named: "Artist").map(\.id), ["a3", "a4", "a5"])
    }

    func testSectionsSortByYearThenUnsortedLast() {
        let sections = build().sections
        XCTAssertEqual(sections.map(\.name), ["Second", "Debut", "Comp", "Singles & Unsorted"])
        XCTAssertEqual(sections.map(\.id), sections.map(\.name))
        XCTAssertEqual(sections.map(\.subtitle), ["1999 · 1 song", "Rock · 2001 · 2 songs", "1 song", "1 song"])
        XCTAssertEqual(sections[1].tracks.map(\.id), ["a2", "a1"])
    }

    func testAlbumLookupPicksFirstLibraryAlbumWithThisArtistsTrack() {
        let sections = build().sections
        XCTAssertEqual(sections.map(\.albumID), ["second", "debut", "comp", nil])
        XCTAssertEqual(sections.map(\.group), [.featured, .singles, .compilations, .albums])
    }

    func testSearchFiltersTracksThenRebuildsSections() {
        let base = build()
        let byTitle = base.searched("open")
        XCTAssertEqual(byTitle.sections.map(\.name), ["Debut"])
        XCTAssertEqual(byTitle.sections[0].subtitle, "Rock · 2001 · 1 song")
        XCTAssertEqual(byTitle.sections[0].group, .singles)
        XCTAssertEqual(byTitle.sections[0].albumID, "debut")
        XCTAssertEqual(base.searched("SECOND").sections.map(\.name), ["Second"])
        XCTAssertEqual(base.searched("nothing").sections, [])
        XCTAssertEqual(base.searched("  "), base)
    }
}
