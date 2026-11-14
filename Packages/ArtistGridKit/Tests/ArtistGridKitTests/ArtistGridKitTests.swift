import XCTest
@testable import ArtistGridKit

final class ArtistGridKitTests: XCTestCase {

    // MARK: - CSV

    func testParseArtistsCSVHandlesQuotedCommasAndAltNames() {
        let csv = """
        name,url,credit,links_work,updated,best
        Kanye West,12nGHPPh5dVTfLuBLVQYzC3QgPxKfvp-jgCoNccvEasM,"Nicole, Edideaur",1,1,true
        Kanye West,abc123,"Alt, Credit",0,0,false
        Playboi Carti,,,1,1,false
        """
        let artists = ArtistGridAPI.parseArtistsCSV(csv)
        XCTAssertEqual(artists.count, 2)
        XCTAssertEqual(artists[0].name, "Kanye West")
        XCTAssertEqual(artists[0].credit, "Nicole, Edideaur")
        XCTAssertTrue(artists[0].isLinkWorking)
        XCTAssertTrue(artists[0].isUpdated)
        XCTAssertTrue(artists[0].isBest)
        XCTAssertEqual(artists[1].name, "Kanye West [Alt]")
        XCTAssertEqual(artists[1].sheetId, "abc123")
    }

    func testImageFilename() {
        XCTAssertEqual(Artist.imageFilename(for: "A$AP Rocky"), "aaprocky.webp")
        XCTAssertEqual(Artist.imageFilename(for: "Kanye West"), "kanyewest.webp")
    }

    // MARK: - Tracker id

    func testTrackerIDExtraction() {
        let id = "12nGHPPh5dVTfLuBLVQYzC3QgPxKfvp-jgCoNccvEasM"
        XCTAssertEqual(TrackerID.extract(from: id), id)
        XCTAssertEqual(
            TrackerID.extract(from: "https://docs.google.com/spreadsheets/d/\(id)/edit#gid=0"),
            id
        )
        XCTAssertNil(TrackerID.extract(from: ""))
    }

    // MARK: - Decoding

    func testDecodesTrackerResponseWithFlexibleFields() throws {
        let json = """
        {
          "name": "Test Tracker",
          "tab": {"name": "Unreleased", "slug": "main", "gid": "123"},
          "tabs": [{"name": "Unreleased", "slug": "main", "gid": "123"}],
          "headers": ["Era", "Name"],
          "credits": "nicole, edideaur",
          "discord": ["https://discord.gg/x"],
          "last_updated": 1790736223,
          "era_dates": [{"date": "06/08/1977", "event": "born", "era": "Era One"}],
          "eras": [
            {
              "name": "Era One",
              "aka": ["Era 1"],
              "stats": {"full": 3, "snippet": 1},
              "color": "#a61c00",
              "cover_art": "https://example.com/a.png",
              "tracks": [
                {
                  "name": {"raw": "Song A (feat. X)", "title": "Song A", "credits": ["(feat. X)"]},
                  "notes": "note text",
                  "track_length": "4:14",
                  "available_length": "Full",
                  "quality": "High Quality",
                  "links": [{"url": "https://pillows.su/f/abc123"}, {"url": "https://x.com", "text": "alt"}]
                },
                {
                  "name": "Bare String Name",
                  "notes": null,
                  "track_length": null,
                  "links": null
                }
              ]
            }
          ]
        }
        """
        let response = try Self.decoder.decode(V3Response.self, from: Data(json.utf8))

        XCTAssertEqual(response.name, "Test Tracker")
        XCTAssertEqual(response.creditsText, "nicole, edideaur")
        XCTAssertEqual(response.discordLinks, ["https://discord.gg/x"])
        XCTAssertEqual(response.eras?.count, 1)

        let era = try XCTUnwrap(response.eras?.first)
        XCTAssertEqual(era.name, "Era One")
        XCTAssertEqual(era.stats?["full"], 3)
        XCTAssertEqual(era.tracks.count, 2)

        let first = era.tracks[0]
        XCTAssertEqual(first.name.title, "Song A")
        XCTAssertEqual(first.name.credits, ["(feat. X)"])
        XCTAssertEqual(first.allLinks.count, 2)

        let second = era.tracks[1]
        XCTAssertEqual(second.name.title, "Bare String Name")
        XCTAssertNil(second.links)
        XCTAssertTrue(second.allLinks.isEmpty)
    }

    // MARK: - Link resolution

    func testTrackSourceDetection() {
        XCTAssertEqual(TrackLinkResolver.source(for: "https://pillows.su/f/abc"), .pillows)
        XCTAssertEqual(TrackLinkResolver.source(for: "https://pillowcase.su/f/abc"), .pillows)
        XCTAssertEqual(TrackLinkResolver.source(for: "https://pixeldrain.com/u/abc123"), .pixeldrain)
        XCTAssertEqual(TrackLinkResolver.source(for: "https://imgur.gg/f/abc123"), .imgur)
        XCTAssertEqual(TrackLinkResolver.source(for: "https://soundcloud.com/a/b"), .soundcloud)
        XCTAssertEqual(TrackLinkResolver.source(for: "https://drive.google.com/file/d/abc/view"), .googledrive)
        XCTAssertEqual(TrackLinkResolver.source(for: "https://exoshare.org/share/abc"), .exoshare)
        XCTAssertEqual(TrackLinkResolver.source(for: "https://youtu.be/abc"), .youtube)
        XCTAssertEqual(TrackLinkResolver.source(for: "https://example.com/x.mp3"), .unknown)
    }

    func testResolutionGoesThroughTheModule() async {
        TrackLinkResolver.linkResolver = nil
        let none = await TrackLinkResolver.resolve("https://pixeldrain.com/u/AbC123")
        XCTAssertNil(none, "no tracker module: nothing resolves")

        TrackLinkResolver.linkResolver = { urls in URL(string: "https://example.com/\(urls.count)") }
        let one = await TrackLinkResolver.resolve("https://pixeldrain.com/u/AbC123")
        XCTAssertEqual(one?.absoluteString, "https://example.com/1")
        TrackLinkResolver.linkResolver = nil
    }

    func testUnconfiguredAPIIsUnavailable() async {
        let api = ArtistGridAPI()
        do {
            _ = try await api.fetchArtists()
            XCTFail("an unconfigured API must not fetch")
        } catch ArtistGridError.unavailable {
        } catch {
            XCTFail("expected .unavailable, got \(error)")
        }
    }

    // MARK: - Search

    func testArtistSearchRanking() {
        let artists = [
            Artist(name: "Kanye West", sheetId: "a"),
            Artist(name: "Kanye West [Alt]", sheetId: "b"),
            Artist(name: "Kid Cudi", sheetId: "c"),
            Artist(name: "Drake", sheetId: "d", credit: "kanye fan"),
        ]
        let results = TrackSearch.artists(artists, matching: "kanye")
        XCTAssertEqual(results.first?.sheetId, "a")
        XCTAssertTrue(results.contains { $0.sheetId == "d" })
        XCTAssertFalse(results.contains { $0.sheetId == "c" })
    }

    // MARK: - Helpers

    private static let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return decoder
    }()
}

// MARK: - Request-count / caching tests

final class MockURLProtocol: URLProtocol {
    static var requestCount = 0
    static var responseBody = Data()
    static var headers: [String: String] = [:]
    /// When `true`, a request carrying `If-None-Match` is answered with a bodyless 304.
    static var honorConditionalRequests = false

    static func reset() {
        requestCount = 0
        responseBody = Data()
        headers = [:]
        honorConditionalRequests = false
    }

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        Self.requestCount += 1
        let isConditional = request.value(forHTTPHeaderField: "If-None-Match") != nil
        let status = (Self.honorConditionalRequests && isConditional) ? 304 : 200

        let response = HTTPURLResponse(
            url: request.url!,
            statusCode: status,
            httpVersion: "HTTP/2",
            headerFields: Self.headers
        )!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        if status != 304 { client?.urlProtocol(self, didLoad: Self.responseBody) }
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}

final class CachingTests: XCTestCase {

    private func makeSession() -> URLSession {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [MockURLProtocol.self]
        return URLSession(configuration: configuration)
    }

    func testFreshnessAvoidsNetworkOnRepeatedCalls() async throws {
        let unique = UUID().uuidString
        MockURLProtocol.reset()
        MockURLProtocol.responseBody = Data(
            "name,url,credit,links_work,updated,best\nKanye West,\(unique),x,1,1,true\n".utf8
        )
        MockURLProtocol.headers = ["ETag": "\"\(unique)\"", "Cache-Control": "public, max-age=1800"]

        let api = ArtistGridAPI(
            configuration: .init(
                artistsCSVURL: URL(string: "https://caching-a.example/\(unique)/artists.csv")!,
                catalogFreshness: 1800
            ),
            session: makeSession()
        )

        _ = try await api.fetchArtists()
        XCTAssertEqual(MockURLProtocol.requestCount, 1, "first fetch should hit the network")

        _ = try await api.fetchArtists()
        XCTAssertEqual(MockURLProtocol.requestCount, 1, "second fetch within freshness should not hit the network")

        _ = try await api.fetchArtists(allowCache: false)
        XCTAssertEqual(MockURLProtocol.requestCount, 2, "a forced refresh should hit the network")
    }

    func testConditionalRequestReturnsCachedBodyWithNoDownload() async throws {
        let unique = UUID().uuidString
        MockURLProtocol.reset()
        MockURLProtocol.honorConditionalRequests = true
        MockURLProtocol.responseBody = Data(
            "name,url,credit,links_work,updated,best\nPlayboi Carti,\(unique),y,1,1,false\n".utf8
        )
        MockURLProtocol.headers = ["ETag": "\"\(unique)\"", "Cache-Control": "public, max-age=0"]

        let api = ArtistGridAPI(
            configuration: .init(
                artistsCSVURL: URL(string: "https://caching-b.example/\(unique)/artists.csv")!,
                catalogFreshness: 0 // always revalidate
            ),
            session: makeSession()
        )

        let first = try await api.fetchArtists()
        XCTAssertEqual(first.first?.name, "Playboi Carti")

        let second = try await api.fetchArtists()
        XCTAssertEqual(second.first?.name, "Playboi Carti")
        XCTAssertEqual(MockURLProtocol.requestCount, 2, "second fetch revalidates (conditional request)")
    }
}

// MARK: - Live integration tests

/// Run with `ARTISTGRID_LIVE=1 swift test` to hit the real endpoints.
final class ArtistGridLiveTests: XCTestCase {

    private func requireLive() throws {
        try XCTSkipUnless(ProcessInfo.processInfo.environment["ARTISTGRID_LIVE"] == "1", "Set ARTISTGRID_LIVE=1 to run")
        ArtistGridAPI.shared = ArtistGridAPI(configuration: .init(
            trackerBaseURL: URL(string: "https://trackerapi.artistgrid.cx"),
            artistsCSVURL: URL(string: "https://artists.artistgrid.cx/artists.csv"),
            assetsBaseURL: URL(string: "https://assets.artistgrid.cx")))
    }

    func testLiveArtistCatalog() async throws {
        try requireLive()
        let artists = try await ArtistGridAPI.shared.fetchArtists(allowCache: false)
        XCTAssertGreaterThan(artists.count, 50)
        XCTAssertTrue(artists.contains { $0.name.localizedCaseInsensitiveContains("Kanye") })
    }

    func testLiveTrackerFetchAndSearch() async throws {
        try requireLive()
        let artists = try await ArtistGridAPI.shared.fetchArtists(allowCache: false)
        guard let artist = artists.first(where: { $0.baseName == "Kanye West" }) else {
            return XCTFail("Kanye West not found in catalog")
        }
        let tracker = try await ArtistGridAPI.shared.fetchTracker(sheetId: artist.sheetId, allowCache: false)
        XCTAssertFalse(tracker.eras?.isEmpty ?? true)
        let hits = TrackSearch.tracks(in: tracker, matching: "benz")
        XCTAssertFalse(hits.isEmpty)
    }
}
