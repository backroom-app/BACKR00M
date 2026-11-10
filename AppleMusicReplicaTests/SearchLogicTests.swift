import XCTest
@testable import AppleMusicReplica

/// Pure search/library logic that had no coverage: the variant demotion that
/// keeps a remix from being the row a tap plays, the identity key that merges
/// one recording across sources, and the Library row order healing.
@MainActor
final class SearchLogicTests: XCTestCase {

    private func song(_ title: String, _ artist: String = "Artist") -> MediaItem {
        MediaItem(
            id: UUID().uuidString,
            title: title,
            artistName: artist,
            albumTitle: nil,
            albumArtistName: nil,
            duration: 180,
            artworkURL: nil,
            source: .localFile(fileURL: URL(fileURLWithPath: "/tmp/x.m4a"))
        )
    }

    // MARK: isVariant

    func testIsVariantNeedsABracketOrDash() {
        XCTAssertTrue(SearchService.isVariant(song("Nights (Remix)")))
        XCTAssertTrue(SearchService.isVariant(song("Nights [Sped Up]")))
        XCTAssertTrue(SearchService.isVariant(song("Nights - Live at Wembley")))
        XCTAssertTrue(SearchService.isVariant(song("Nights (Mixed)")))
        // The word alone in a plain title is not a variant.
        XCTAssertFalse(SearchService.isVariant(song("Live Forever")))
        XCTAssertFalse(SearchService.isVariant(song("Nights")))
        XCTAssertFalse(SearchService.isVariant(song("Nights (feat. Someone)")))
    }

    // MARK: variantKey

    func testVariantKeyDropsBracketsAndDashSuffix() {
        let plain = SearchService.variantKey(song("Nights", "Frank Ocean"))
        XCTAssertEqual(plain, "nights|frank ocean")
        XCTAssertEqual(SearchService.variantKey(song("Nights (Remix)", "Frank Ocean")), plain)
        XCTAssertEqual(SearchService.variantKey(song("Nights [Live]", "Frank Ocean")), plain)
        XCTAssertEqual(SearchService.variantKey(song("Nights - Sped Up", "Frank Ocean")), plain)
        // Another artist's song of the same name is a different key.
        XCTAssertNotEqual(SearchService.variantKey(song("Nights", "Avicii")), plain)
    }

    // MARK: demoteVariants

    func testVariantGoesBelowItsPlainTwin() {
        let remix = song("Nights (Remix)")
        let plain = song("Nights")
        let other = song("Pink + White")
        let out = SearchService.demoteVariants([remix, plain, other])
        XCTAssertEqual(out.map(\.id), [plain.id, other.id, remix.id])
    }

    func testVariantWithoutAPlainTwinKeepsItsPlace() {
        let remix = song("Nights (Remix)")
        let other = song("Pink + White")
        let out = SearchService.demoteVariants([remix, other])
        XCTAssertEqual(out.map(\.id), [remix.id, other.id])
    }

    func testDemotionIsPerArtist() {
        let remix = song("Nights (Remix)", "Avicii")
        let plain = song("Nights", "Frank Ocean")
        let out = SearchService.demoteVariants([remix, plain])
        XCTAssertEqual(out.map(\.id), [remix.id, plain.id])
    }

    // MARK: CatalogMerge identity

    func testLeadingArtist() {
        XCTAssertEqual(CatalogMerge.leadingArtist("Daft Punk, Pharrell Williams & Nile Rodgers"), "Daft Punk")
        XCTAssertEqual(CatalogMerge.leadingArtist("Drake feat. Rihanna"), "Drake")
        XCTAssertEqual(CatalogMerge.leadingArtist("Adele"), "Adele")
    }

    func testReleaseQualifiersDoNotSplitARecording() {
        XCTAssertEqual(
            CatalogMerge.matchKey(title: "Get Lucky", artist: "Daft Punk"),
            CatalogMerge.matchKey(title: "Get Lucky (Radio Edit - feat. Pharrell Williams and Nile Rodgers)",
                                  artist: "Daft Punk, Pharrell Williams & Nile Rodgers"))
    }

    func testARemixIsADifferentRecording() {
        XCTAssertNotEqual(
            CatalogMerge.matchKey(title: "Blinding Lights", artist: "The Weeknd"),
            CatalogMerge.matchKey(title: "Blinding Lights (Remix)", artist: "The Weeknd"))
    }

    func testMergeKeepsOneRowPerRecordingInArrivalOrder() {
        let a = song("Get Lucky", "Daft Punk")
        let b = song("Nights", "Frank Ocean")
        let merged = CatalogMerge.merge([a, b], query: "x")
        XCTAssertEqual(merged.rows.map(\.id), [a.id, b.id])
        XCTAssertTrue(merged.alternates.isEmpty)
    }

    // MARK: LibraryRow.order

    func testEmptyOrderIsTheDefault() {
        XCTAssertEqual(LibraryRow.order(from: ""), LibraryRow.allCases)
        XCTAssertEqual(LibraryRow.order(from: LibraryRow.defaultOrder), LibraryRow.allCases)
    }

    func testStoredOrderIsKeptAndMissingRowsAppended() {
        XCTAssertEqual(LibraryRow.order(from: "songs,albums"),
                       [.songs, .albums, .playlists, .artists, .favorites])
    }

    func testUnknownAndDuplicateKeysAreDropped() {
        XCTAssertEqual(LibraryRow.order(from: "bogus,songs,songs,favorites"),
                       [.songs, .favorites, .playlists, .artists, .albums])
    }

    // MARK: RecentSearches

    func testRememberingMovesATermToTheFrontIgnoringCase() {
        XCTAssertEqual(RecentSearches.remembering(" Nights ", in: "rodeo\nnights"), "Nights\nrodeo")
        XCTAssertEqual(RecentSearches.remembering("rodeo", in: ""), "rodeo")
    }

    func testRememberingSkipsShortTermsAndKeepsFifty() {
        XCTAssertNil(RecentSearches.remembering(" a ", in: "rodeo"))
        let full = (1...50).map { "term \($0)" }.joined(separator: "\n")
        let updated = RecentSearches.remembering("new", in: full)
        XCTAssertEqual(updated.map(RecentSearches.list(from:))?.count, 50)
        XCTAssertEqual(updated.map(RecentSearches.list(from:))?.first, "new")
        XCTAssertEqual(updated.map(RecentSearches.list(from:))?.last, "term 49")
    }
}
