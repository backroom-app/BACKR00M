import XCTest
@testable import AppleMusicReplica

/// Locks in the album-grouping rules: albums are grouped by ALBUM TITLE
/// plus ARTIST (title alone merged Queen's and ABBA's "Greatest Hits").
/// "feat." credits and per-track variants must NOT split one album into
/// many (the "billion duplicate albums" bug): the artist half strips feat
/// credits and prefers the album artist, then the curated folder artist.
/// The key is the single source of truth for both the Library grid and the
/// artwork slots.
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

    func testDifferentAlbumArtistsStayDistinct() {
        // Same title, different album artists → DIFFERENT keys (Queen's vs
        // ABBA's "Greatest Hits" never share an album or a cover).
        let a = item(artist: "Artist", albumArtist: "Artist", album: "Album")
        let b = item(artist: "Someone Else", albumArtist: "Someone Else", album: "Album")
        XCTAssertNotEqual(ArtworkStore.albumKey(for: a), ArtworkStore.albumKey(for: b))
    }

    func testCaseInsensitiveTitleAndArtist() {
        let a = item(artist: "Artist", albumArtist: nil, album: "Greatest Hits")
        let b = item(artist: "ARTIST", albumArtist: nil, album: "GREATEST HITS")
        XCTAssertEqual(ArtworkStore.albumKey(for: a), ArtworkStore.albumKey(for: b))
    }

    func testFeatVariantsCollapseToSameAlbum() {
        let a = item(artist: "Artist", albumArtist: "Artist", album: "Album")
        let b = item(artist: "Artist feat. Guest", albumArtist: "Artist feat. Guest", album: "Album")
        XCTAssertEqual(ArtworkStore.albumKey(for: a), ArtworkStore.albumKey(for: b))
    }

    func testMissingAlbumArtistFallsBackToTrackArtist() {
        // No album artist: the track artist is the artist half. Same track
        // artist → ONE bucket; different track artists → two.
        let a = item(artist: "Artist", albumArtist: nil, album: "Various Album")
        let b = item(artist: "Artist", albumArtist: nil, album: "Various Album")
        let c = item(artist: "Someone Else", albumArtist: nil, album: "Various Album")
        XCTAssertEqual(ArtworkStore.albumKey(for: a), ArtworkStore.albumKey(for: b))
        XCTAssertNotEqual(ArtworkStore.albumKey(for: a), ArtworkStore.albumKey(for: c))
    }

    func testDifferentArtistsSameTitleSplit() {
        // Same album title, different artists → DISTINCT keys (the fix).
        let a = item(artist: "Artist", albumArtist: "Artist", album: "Greatest Hits")
        let b = item(artist: "Other", albumArtist: "Other", album: "Greatest Hits")
        XCTAssertNotEqual(ArtworkStore.albumKey(for: a), ArtworkStore.albumKey(for: b))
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

    func testGroupSplitsSameTitleAcrossArtists() {
        let tracks = [
            item(artist: "Queen", albumArtist: "Queen", album: "Greatest Hits"),
            item(artist: "ABBA", albumArtist: "ABBA", album: "Greatest Hits"),
        ]
        let albums = MediaLibrary.group(intoAlbums: tracks)
        XCTAssertEqual(albums.count, 2)
    }

    /// Merge suggestions key: version noise in brackets must not split one
    /// album into several suggestion buckets.
    func testMergeSuggestionKeyStripsVersionNoise() {
        XCTAssertEqual(AlbumMergeSuggestions.foldAlbumTitle("Rodeo [V2] (Deluxe)"), "rodeo")
        XCTAssertEqual(AlbumMergeSuggestions.foldAlbumTitle("16*29"), "1629")
    }
}
