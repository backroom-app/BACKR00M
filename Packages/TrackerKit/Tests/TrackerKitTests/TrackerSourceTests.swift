import XCTest
@testable import TrackerKit

final class TrackerSourceTests: XCTestCase {
    private static let tracker = Data(#"{"name":"Site Tracker","eras":[{"name":"Era One","tracks":[{"name":{"raw":"Song","title":"Song"},"track_length":"2:31","links":[{"url":"https://example.com/a.mp3"}]}]}]}"#.utf8)

    private actor Calls {
        var reads: [String] = []
        func add(_ id: String) { reads.append(id) }
    }

    func testArtistsFromEveryListingModuleAreTaggedWithIt() async throws {
        let site = TrackerSource(id: "mysite", name: "My Site",
                                 artists: { [Artist(name: "Artist A", sheetId: "a", imageURL: "https://mysite.example/a.jpg")] },
                                 read: { _ in Self.tracker })
        let reader = TrackerSource(id: "trackers", name: "Trackers", read: { _ in Self.tracker })
        let api = TrackerAPI(configuration: .init(sources: [site, reader]))
        let artists = try await api.fetchArtists()
        XCTAssertEqual(artists.map(\.name), ["Artist A"])
        XCTAssertEqual(artists.first?.source, "mysite")
        XCTAssertEqual(api.artistImageURL(for: artists[0])?.absoluteString, "https://mysite.example/a.jpg")
    }

    func testAnArtistsTrackerIsReadByTheModuleThatListedIt() async throws {
        let calls = Calls()
        let site = TrackerSource(id: "mysite", name: "My Site", read: { id in await calls.add("mysite:" + id); return Self.tracker })
        let other = TrackerSource(id: "other", name: "Other", read: { id in await calls.add("other:" + id); return Self.tracker })
        let api = TrackerAPI(configuration: .init(sources: [other, site]))
        let response = try await api.fetchTracker(for: Artist(name: "A", sheetId: "a1", source: "mysite"))
        XCTAssertEqual(response.eras?.first?.tracks.first?.trackLength, "2:31")
        _ = try await api.fetchTracker(for: Artist(name: "A", sheetId: "a1", source: "mysite"))
        let reads = await calls.reads
        XCTAssertEqual(reads, ["mysite:a1"], "read once by its own module, then kept")
    }

    func testALinkIsReadByTheFirstModuleThatCanReadIt() async throws {
        let refuses = TrackerSource(id: "first", name: "First", read: { _ in throw TrackerError.unavailable })
        let reads = TrackerSource(id: "trackers", name: "Trackers", read: { _ in Self.tracker })
        let api = TrackerAPI(configuration: .init(sources: [refuses, reads]))
        let found = try await api.fetchTracker(link: "https://docs.google.com/spreadsheets/d/abc/edit")
        XCTAssertEqual(found.source, "trackers")
        XCTAssertEqual(found.response.name, "Site Tracker")
    }

    func testAnArtistWhoseModuleIsGoneIsUnavailable() async {
        let api = TrackerAPI(configuration: .init(sources: []))
        do {
            _ = try await api.fetchTracker(for: Artist(name: "A", sheetId: "a1", source: "removed"))
            XCTFail("a removed module's artist can't be read")
        } catch TrackerError.unavailable {
        } catch {
            XCTFail("expected unavailable, got \(error)")
        }
    }

    func testCatalogArtistsStillUseTheAssetServer() {
        let api = TrackerAPI(configuration: .init(assetsBaseURL: URL(string: "https://assets.example")))
        XCTAssertEqual(api.artistImageURL(for: Artist(name: "Kanye West", sheetId: "x"))?.absoluteString,
                       "https://assets.example/webp/kanyewest.webp")
        XCTAssertNil(api.artistImageURL(for: Artist(name: "Kanye West", sheetId: "x", source: "mysite")),
                     "a module's artist without a picture gets none from the catalog's server")
    }
}
