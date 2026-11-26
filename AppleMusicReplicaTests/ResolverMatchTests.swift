import XCTest
@testable import Backroom

/// Locks in the module match rules: a catalog row resolves to full-length
/// audio only when the candidate shares a TITLE word AND an ARTIST word.
/// Title alone ("Hello" by Adele vs "Hello" by Lionel Richie) must be
/// rejected — playing the wrong song is worse than reporting no match.
@MainActor
final class ResolverMatchTests: XCTestCase {

    private func catalog(title: String, artist: String) -> MediaItem {
        MediaItem(
            id: UUID().uuidString,
            title: title,
            artistName: artist,
            albumTitle: "Album",
            albumArtistName: artist,
            duration: 180,
            artworkURL: nil,
            source: .localFile(fileURL: URL(fileURLWithPath: "/tmp/x.m4a"))
        )
    }

    private func candidate(title: String, artist: String) -> ModuleTrack {
        ModuleTrack(id: UUID().uuidString, title: title, artistName: artist,
                    albumTitle: nil, albumArtistName: nil,
                    duration: 180, artworkURL: nil)
    }

    func testTitleOnlyMatchIsRejected() {
        let item = catalog(title: "Hello", artist: "Adele")
        let wrong = candidate(title: "Hello", artist: "Lionel Richie")
        XCTAssertNil(PlaybackResolver.shared.bestMatch(for: item, in: [wrong]))
    }

    func testTitlePlusArtistMatchIsAccepted() {
        let item = catalog(title: "Hello", artist: "Adele")
        let right = candidate(title: "Hello", artist: "Adele")
        XCTAssertEqual(PlaybackResolver.shared.bestMatch(for: item, in: [right])?.id, right.id)
    }

    func testArtistInYouTubeTitleCounts() {
        // YouTube often carries the artist only in the title.
        let item = catalog(title: "Hello", artist: "Adele")
        let yt = candidate(title: "Adele - Hello (Official Video)", artist: "Various")
        XCTAssertEqual(PlaybackResolver.shared.bestMatch(for: item, in: [yt])?.id, yt.id)
    }

    func testFeatVariantStillResolves() {
        let item = catalog(title: "Song", artist: "Artist")
        let feat = candidate(title: "Song", artist: "Artist feat. Guest")
        XCTAssertEqual(PlaybackResolver.shared.bestMatch(for: item, in: [feat])?.id, feat.id)
    }

    func testBestOfSeveralCandidatesWins() {
        let item = catalog(title: "Hello", artist: "Adele")
        let wrong = candidate(title: "Hello", artist: "Lionel Richie")
        let right = candidate(title: "Hello", artist: "Adele")
        XCTAssertEqual(PlaybackResolver.shared.bestMatch(for: item, in: [wrong, right])?.id, right.id)
    }

    func testAccentedArtistMatchesUnaccentedLibraryArtist() {
        let item = catalog(title: "Halo", artist: "Beyoncé")
        let right = candidate(title: "Halo", artist: "Beyonce")
        XCTAssertEqual(PlaybackResolver.shared.bestMatch(for: item, in: [right])?.id, right.id)
    }

    func testLongTitleAloneWithWrongArtistIsRejected() {
        let item = catalog(title: "Take Me Home Tonight", artist: "Eddie Money")
        let wrong = candidate(title: "Take Me Home Tonight", artist: "Cover Band")
        XCTAssertNil(PlaybackResolver.shared.bestMatch(for: item, in: [wrong]))
    }
    func testOneSharedWordIsNotTheSameArtist() {
        let item = catalog(title: "Hello", artist: "Lil Wayne")
        let wrong = candidate(title: "Hello", artist: "Lil Baby")
        XCTAssertNil(PlaybackResolver.shared.bestMatch(for: item, in: [wrong]))
    }

    func testFeaturedArtistsDoNotBlockTheLeadArtistMatch() {
        let item = catalog(title: "Hello", artist: "Lil Wayne feat. Drake")
        let right = candidate(title: "Hello", artist: "Lil Wayne")
        XCTAssertEqual(PlaybackResolver.shared.bestMatch(for: item, in: [right])?.id, right.id)
    }
    func testArtistAloneIsRejected() {
        let item = catalog(title: "Hello", artist: "Adele")
        let wrong = candidate(title: "Adele - Someone Like You", artist: "Adele")
        XCTAssertNil(PlaybackResolver.shared.bestMatch(for: item, in: [wrong]))
    }

    func testWrongArtistDoesNotHideAGoodMatch() {
        let item = catalog(title: "Take Me Home Tonight", artist: "Money")
        let cover = candidate(title: "Take Me Home Tonight", artist: "Cover Band")
        let right = candidate(title: "Take Me", artist: "Money")
        XCTAssertEqual(PlaybackResolver.shared.bestMatch(for: item, in: [cover, right])?.id, right.id)
    }

    func testStudioUploadBeatsALiveTakeNamingTheArtist() {
        let item = catalog(title: "Love Story", artist: "Taylor Swift")
        let live = candidate(title: "Taylor Swift - Love Story (Live)", artist: "Taylor Swift")
        let studio = candidate(title: "Love Story", artist: "Taylor Swift")
        XCTAssertEqual(PlaybackResolver.shared.bestMatch(for: item, in: [live, studio])?.id, studio.id)
    }

    func testUnpluggedTakeIsAnotherVersion() {
        let item = catalog(title: "Layla", artist: "Eric Clapton")
        let unplugged = candidate(title: "Eric Clapton - Layla (Unplugged)", artist: "Eric Clapton")
        let studio = candidate(title: "Layla", artist: "Eric Clapton")
        XCTAssertEqual(PlaybackResolver.shared.bestMatch(for: item, in: [unplugged, studio])?.id, studio.id)
    }

    func testNamesMadeOfCommonWordsStillMatch() {
        let music = catalog(title: "Music", artist: "Madonna")
        let frozen = candidate(title: "Frozen", artist: "Madonna")
        let right = candidate(title: "Music", artist: "Madonna")
        XCTAssertEqual(PlaybackResolver.shared.bestMatch(for: music, in: [frozen, right])?.id, right.id)
        let hello = candidate(title: "Hello", artist: "The Music")
        XCTAssertEqual(PlaybackResolver.shared.bestMatch(for: catalog(title: "Hello", artist: "The Music"), in: [hello])?.id, hello.id)
        let stranger = candidate(title: "Take Me Home", artist: "Cover Band")
        XCTAssertNil(PlaybackResolver.shared.bestMatch(for: catalog(title: "Take Me Home", artist: "The The"), in: [stranger]))
    }
}
