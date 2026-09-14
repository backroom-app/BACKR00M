import XCTest
@testable import AppleMusicReplica

/// Locks in the album-grouping rules: albums are grouped by ALBUM TITLE only,
/// never artist. "feat." credits and different per-track artists must NOT
/// split one album into many (the "billion duplicate albums" bug). The key is
/// the single source of truth for both the Library grid and the artwork slots.
final class AlbumGroupingTests: XCTestCase {

    private func item(artist: String?, albumArtist: String?, album: String) -> MediaItem {
        MediaItem(
            id: UUID().uuidString,
            title: "Song",
            artistName: artist ?? "",
            albumTitle: album,
            albumArtistName: albumArtist,
            duration: 180,
            artworkURL: nil,
            source: .localFile(fileURL: URL(fileURLWithPath: "/tmp/x.m4a"))
        )
    }

    // MARK: - albumKey (grouping)

    func testTitleOnlyIgnoresArtist() {
        let a = item(artist: "Artist", albumArtist: "Artist", album: "Album")
        let b = item(artist: "Someone Else", albumArtist: "Someone Else", album: "Album")
        XCTAssertEqual(ArtworkStore.albumKey(for: a), ArtworkStore.albumKey(for: b))
    }

    func testCaseInsensitiveTitle() {
        let a = item(artist: "Artist", albumArtist: nil, album: "Greatest Hits")
        let b = item(artist: "Other", albumArtist: nil, album: "GREATEST HITS")
        XCTAssertEqual(ArtworkStore.albumKey(for: a), ArtworkStore.albumKey(for: b))
    }

    func testFeatVariantsCollapseToSameAlbum() {
        let a = item(artist: "Artist", albumArtist: "Artist", album: "Album")
        let b = item(artist: "Artist feat. Guest", albumArtist: "Artist feat. Guest", album: "Album")
        XCTAssertEqual(ArtworkStore.albumKey(for: a), ArtworkStore.albumKey(for: b))
    }

    func testMissingAlbumArtistGroupsByTitleOnly() {
        // Same album, two different track artists, no album artist → ONE bucket.
        let a = item(artist: "Artist", albumArtist: nil, album: "Various Album")
        let b = item(artist: "Someone Else", albumArtist: nil, album: "Various Album")
        XCTAssertEqual(ArtworkStore.albumKey(for: a), ArtworkStore.albumKey(for: b))
    }

    func testDifferentArtistsSameTitleCollapse() {
        // Same album title, different artists → SAME key (title-only grouping).
        let a = item(artist: "Artist", albumArtist: "Artist", album: "Greatest Hits")
        let b = item(artist: "Other", albumArtist: "Other", album: "Greatest Hits")
        XCTAssertEqual(ArtworkStore.albumKey(for: a), ArtworkStore.albumKey(for: b))
    }

    func testDifferentTitlesStayDistinct() {
        let a = item(artist: "Artist", albumArtist: nil, album: "Album One")
        let b = item(artist: "Artist", albumArtist: nil, album: "Album Two")
        XCTAssertNotEqual(ArtworkStore.albumKey(for: a), ArtworkStore.albumKey(for: b))
    }

    func testUntaggedAlbumReturnsNil() {
        let a = MediaItem(
            id: "x", title: "Song", artistName: "Artist",
            albumTitle: nil, albumArtistName: nil, duration: 180,
            artworkURL: nil, source: .localFile(fileURL: URL(fileURLWithPath: "/tmp/x.m4a"))
        )
        XCTAssertNil(ArtworkStore.albumKey(for: a))
    }

    func testGroupCollapsesFeatDuplicates() {
        let tracks = [
            item(artist: "Artist", albumArtist: "Artist", album: "Album"),
            item(artist: "Artist feat. Guest", albumArtist: "Artist feat. Guest", album: "Album"),
        ]
        let albums = MediaLibrary.group(intoAlbums: tracks)
        XCTAssertEqual(albums.count, 1)
    }
}