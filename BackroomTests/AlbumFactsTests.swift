import XCTest
@testable import Backroom

final class AlbumFactsTests: XCTestCase {
    private typealias Apple = AppleSearchSuggestions

    func testPageArtworkAsksForFullSquare() {
        let html = #"<meta property="og:image" content="https://is1-ssl.mzstatic.com/image/thumb/a/b.jpg/1200x630wp-60.jpg">"#
        XCTAssertEqual(Apple.pageArtwork(in: html), "https://is1-ssl.mzstatic.com/image/thumb/a/b.jpg/1400x1400bb.jpg")
    }

    func testPageArtworkIgnoresOtherHosts() {
        XCTAssertNil(Apple.pageArtwork(in: #"<meta property="og:image" content="https://example.com/x/1200x630.jpg">"#))
    }

    func testPageNotesKeepsItalicsAndBreaks() {
        let html = #"<p data-testid="truncate-text">One <i>Two</i><br>Three &amp; Four</p>"#
        XCTAssertEqual(Apple.pageNotes(in: html), "One *Two*\nThree & Four")
    }

    func testNotesTagWithAttributesStaysBalanced() {
        XCTAssertEqual(Apple.notesMarkdown(#"<i class="x">Utopia</i>"#), "*Utopia*")
    }

    func testLiteralStarsInNotesStayStars() {
        XCTAssertEqual(Apple.notesMarkdown("Rated 5 * of 5 &#42; <i>Live</i>"), #"Rated 5 \* of 5 \* *Live*"#)
    }

    func testPageNotesEmptyIsNil() {
        XCTAssertNil(Apple.pageNotes(in: #"<p data-testid="truncate-text"> </p>"#))
    }

    func testTermsKeepOrderAndPreferDisplayTerm() {
        let json = #"{"results":{"suggestions":[{"kind":"topResults"},{"kind":"terms","displayTerm":"a","searchTerm":"x"},{"kind":"terms","searchTerm":"b"}]}}"#
        XCTAssertEqual(Apple.terms(in: Data(json.utf8)), ["a", "b"])
    }

    func testUnreadableSuggestionsAreNotAnEmptyList() {
        XCTAssertNil(Apple.terms(in: Data(#"{"errors":[{"status":"401"}]}"#.utf8)))
        XCTAssertEqual(Apple.terms(in: Data(#"{"results":{"suggestions":[]}}"#.utf8)), [])
    }

    func testAmpFactsSkipMusicGenre() {
        let json = #"{"data":[{"attributes":{"genreNames":["Music","Pop"],"releaseDate":"2020-03-20","editorialNotes":{"short":"Short"}}}]}"#
        let facts = Apple.albumFacts(in: Data(json.utf8))
        XCTAssertEqual(facts?.headerLine, "Pop · 2020")
        XCTAssertEqual(facts?.notes, "Short")
    }

    func testTrackGenreAndYearFillAMissingHeaderLine() {
        let entry: [String: Any] = ["primaryGenreName": "Pop", "releaseDate": "2020-03-20T07:00:00Z"]
        let pageOnly = Apple.AlbumFacts(headerLine: nil, notes: "Notes")
        XCTAssertEqual(Apple.withTrackFallback(pageOnly, entry: entry)?.headerLine, "Pop · 2020")
        XCTAssertEqual(Apple.withTrackFallback(pageOnly, entry: entry)?.notes, "Notes")
        let filler: [String: Any] = ["primaryGenreName": "Music", "releaseDate": "2020-03-20T07:00:00Z"]
        XCTAssertEqual(Apple.withTrackFallback(nil, entry: filler)?.headerLine, "2020")
    }

    func testArtistFacts() {
        let json = #"{"data":[{"attributes":{"bornOrFormed":"1990","origin":"Toronto"}}]}"#
        let facts = Apple.artistFacts(in: Data(json.utf8))
        XCTAssertEqual(facts.born, "1990")
        XCTAssertEqual(facts.from, "Toronto")
    }

    func testSavedAlbumFactsStillDecode() throws {
        let saved = try JSONDecoder().decode(Apple.AlbumFacts.self, from: Data(#"{"headerLine":"x","artworkFile":"y.jpg"}"#.utf8))
        XCTAssertEqual(saved.artworkFile, "y.jpg")
    }

    private func catalogRow(_ id: String) -> MediaItem {
        MediaItem(id: id, title: "Song", artistName: "Artist", albumTitle: "Album", albumArtistName: "Artist",
                  duration: 200, artworkURL: URL(string: "https://example.com/a.jpg"),
                  source: .catalogTrack(provider: "itunes", trackID: "1", streamURL: URL(string: "https://example.com/1")!))
    }

    @MainActor
    func testChosenCoverIsTheAlbumsOwn() {
        let row = catalogRow("catalog.itunes:1")
        let chosen = [row.id: DatabaseStore.TagOverride(customArtworkPath: "/covers/mine.jpg")]
        XCTAssertTrue(AlbumFactsStore.hasOwnCover(row, overrides: chosen))
    }

    @MainActor
    func testRowWithoutChosenCoverMayTakeApplesCover() {
        XCTAssertFalse(AlbumFactsStore.hasOwnCover(catalogRow("catalog.itunes:1"), overrides: [:]))
    }

    @MainActor
    func testCoverNeverDownloadedIsStillMissing() {
        let facts = Apple.AlbumFacts(headerLine: "Pop", notes: nil, artworkURL: "https://example.com/a.jpg", artworkFile: nil)
        XCTAssertTrue(AlbumFactsStore.coverMissing(facts, saved: { URL(fileURLWithPath: "/Artwork/" + $0) }))
    }

    @MainActor
    func testCoverWhoseFileIsGoneIsMissing() {
        let facts = Apple.AlbumFacts(headerLine: nil, notes: nil, artworkURL: "https://example.com/a.jpg", artworkFile: "a.jpg")
        XCTAssertTrue(AlbumFactsStore.coverMissing(facts, saved: { _ in nil }))
    }

    @MainActor
    func testSavedCoverOrNoCoverIsNotMissing() {
        let saved = Apple.AlbumFacts(headerLine: nil, notes: nil, artworkURL: "https://example.com/a.jpg", artworkFile: "a.jpg")
        XCTAssertFalse(AlbumFactsStore.coverMissing(saved, saved: { URL(fileURLWithPath: "/Artwork/" + $0) }))
        XCTAssertFalse(AlbumFactsStore.coverMissing(Apple.AlbumFacts(), saved: { _ in nil }))
    }

    func testFactsLeaveSettingsOnlyOnceTheirFileIsSaved() {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try? FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let defaults = FileDefaults(url: root.appendingPathComponent("settings.json"),
                                    backupURL: root.appendingPathComponent("settings.backup.json"))
        let facts: AlbumFactsStore.Saved = [
            "red|taylor swift": Apple.AlbumFacts(notes: "Notes", artworkURL: "https://example.com/a.jpg", artworkFile: "red.jpg"),
        ]
        defaults.set(try? JSONEncoder().encode(facts), forKey: "AMRAlbumFacts.v2")
        let url = root.appendingPathComponent("Album Facts.json")
        let file = SavedFile<AlbumFactsStore.Saved>(url: url, backupURL: url.appendingPathExtension("backup"), format: .json)
        AlbumFactsStore.moveFromSettings(file: file, defaults: defaults)
        Work.io.flushBlocking()
        XCTAssertEqual(file.value?["red|taylor swift"]?.artworkFile, "red.jpg")
        XCTAssertTrue(FileManager.default.fileExists(atPath: url.path))
        XCTAssertNil(defaults.data(forKey: "AMRAlbumFacts.v2"))
    }
}
