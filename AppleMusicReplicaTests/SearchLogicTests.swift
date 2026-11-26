import XCTest
@testable import Backroom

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

    private func catalogRow(_ provider: SearchProviderID, _ id: String, _ title: String = "Nights",
                            _ artist: String = "Frank Ocean") -> MediaItem {
        MediaItem.catalog(provider: provider, trackID: id, title: title, artist: artist, album: nil,
                          duration: nil, artworkURL: nil, streamURL: URL(string: "https://x.example/a.m4a")!)
    }

    private func moduleRow(_ moduleID: String) -> MediaItem {
        MediaItem(id: "module.\(moduleID):2", title: "Nights", artistName: "Frank Ocean", albumTitle: nil,
                  albumArtistName: nil, duration: 180, artworkURL: nil,
                  source: .moduleTrack(moduleID: moduleID, trackID: "2"))
    }

    func testSourceLabelAndStoreID() {
        XCTAssertEqual(moduleRow("com.x.YTMusic").sourceLabel, "YouTube Music")
        XCTAssertEqual(moduleRow("other").sourceLabel, "other")
        XCTAssertEqual(catalogRow(.itunes, "1").sourceLabel, "Apple Music")
        XCTAssertEqual(catalogRow(.itunes, "1").appleStoreID, "1")
        XCTAssertNil(catalogRow(.deezer, "1").appleStoreID)
        XCTAssertEqual(song("Nights").sourceLabel, "Library")
    }

    func testAudioOrderPutsTheLocalFileFirst() {
        let local = song("Nights", "Frank Ocean")
        let catalog = catalogRow(.itunes, "1")
        XCTAssertEqual(CatalogMerge.audioOrder([catalog, local]).map(\.id), [local.id, catalog.id])
    }

    func testMergeKeepsOneRowPerSourceForTheSameSong() {
        let first = catalogRow(.itunes, "1")
        let second = catalogRow(.itunes, "2")
        XCTAssertEqual(CatalogMerge.merge([first, second]).rows.map(\.id), [first.id])
    }

    func testRelevanceScore() {
        let row = catalogRow(.itunes, "1")
        XCTAssertEqual(SearchRelevance.score(row, query: "nights"), 7)
        XCTAssertEqual(SearchRelevance.score(row, query: "  "), 0)
    }

    func testProviderRawValuesStay() {
        XCTAssertEqual(SearchProviderID.allCases.map(\.rawValue), ["itunes", "deezer", "youtube"])
    }

    func testITunesThumbnailGrowsToFullSize() {
        let grown = SearchHTTP.artworkSized("https://is1-ssl.mzstatic.com/image/thumb/Music/v4/a/b.jpg/100x100bb.jpg", to: 1400)
        XCTAssertEqual(grown?.absoluteString, "https://is1-ssl.mzstatic.com/image/thumb/Music/v4/a/b.jpg/1400x1400bb.jpg")
    }

    func testArtworkTemplateFillsEverySlot() {
        let filled = SearchHTTP.artworkSized("https://is1-ssl.mzstatic.com/image/thumb/a/b.jpg/{w}x{h}{c}.{f}", to: 600)
        XCTAssertEqual(filled?.absoluteString, "https://is1-ssl.mzstatic.com/image/thumb/a/b.jpg/600x600bb.jpg")
    }

    func testStorefrontFollowsTheCountry() {
        XCTAssertEqual(AppleStorefront.code(region: "GB"), "gb")
        XCTAssertEqual(AppleStorefront.code(region: "JP"), "jp")
        XCTAssertEqual(AppleStorefront.code(region: nil), "us")
        XCTAssertEqual(AppleStorefront.code(region: "001"), "us")
    }

    func testTopSongsOrderIgnoresFeaturedCredit() {
        let alpha = song("Alpha")
        let beta = song("Beta (feat. Someone)")
        let ordered = SearchService.reorder(songs: [alpha, beta], to: ["Beta", "Alpha"])
        XCTAssertEqual(ordered.map(\.id), [beta.id, alpha.id])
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

    func testAskingForTheRemixKeepsItOnTop() {
        let remix = song("Nights (Remix)")
        let plain = song("Nights")
        let out = SearchService.demoteVariants([plain, remix], query: "nights remix")
        XCTAssertEqual(out.map(\.id), [remix.id, plain.id])
    }

    func testSpotifyOrderWinsOverATypedRemix() {
        let remix = song("Nights (Remix)")
        let plain = song("Nights")
        let out = SearchService.demoteVariants([plain, remix], query: "nights remix", spotifyOrdered: true)
        XCTAssertEqual(out.map(\.id), [plain.id, remix.id])
    }

    func testAskingForTheLiveTakeKeepsItInItsRankedRow() {
        let live = song("Nights (Live)")
        let plain = song("Nights")
        let rows = SearchService.buildRows(
            ranked: [AppleSearchRanking.CatalogItem(kind: "song", id: "x", title: live.title, subtitle: "", artworkURL: nil, url: nil, key: CatalogMerge.matchKey(live), isExplicit: false)],
            songs: [live, plain], albums: [], query: "nights live")
        guard case .song(let first)? = rows.first else { return XCTFail("no song row") }
        XCTAssertEqual(first.id, live.id)
    }

    func testSpotifyOrderBeatsAppleIDPositions() {
        let order = AppleSearchRanking.Order(appleIDs: ["a", "b"], keys: ["ka", "kb"]).preferring(["kb", "ka"])
        XCTAssertEqual(order.position(appleID: "a", key: "ka"), 1)
        XCTAssertEqual(order.position(appleID: "b", key: "kb"), 0)
    }

    func testRecentSearchWithALineBreakStaysOneTerm() {
        let raw = RecentSearches.remembering("frank\nocean", in: "") ?? ""
        XCTAssertEqual(RecentSearches.list(from: raw), ["frank ocean"])
    }

    func testRemovingARecentSearchDropsOnlyThatTerm() {
        XCTAssertEqual(RecentSearches.removing("b", from: "a\nb\nc"), "a\nc")
    }

    func testPlusSignInASearchTermIsEscaped() {
        var components = URLComponents(string: "https://itunes.apple.com/search")!
        components.queryItems = [URLQueryItem(name: "term", value: "c++ & a+b")]
        XCTAssertEqual(components.plusSafeURL?.absoluteString, "https://itunes.apple.com/search?term=c%2B%2B%20%26%20a%2Bb")
        XCTAssertEqual(components.plusSafeQuery, "term=c%2B%2B%20%26%20a%2Bb")
    }

    func testCardSubtitleDecodesWebCodes() {
        let window = #"<p class="product-lockup__subtitle">Simon &amp; Garfunkel &#39;68</p>"#
        XCTAssertEqual(AppleArtistPageFetch.subtitle(near: window), "Simon & Garfunkel '68")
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
        let merged = CatalogMerge.merge([a, b])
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

    // MARK: Search page parsing

    func testSnapshotWithOnlyNonSongItemsIsNotEmpty() {
        let artist = AppleSearchRanking.CatalogItem(
            kind: "artist", id: "1", title: "Adele", subtitle: "Artist",
            artworkURL: nil, url: nil, key: "adele|", isExplicit: false)
        let snapshot = AppleSearchRanking.Snapshot(order: AppleSearchRanking.Order(), items: [artist])
        XCTAssertFalse(snapshot.isEmpty)
        XCTAssertTrue(AppleSearchRanking.Snapshot(order: AppleSearchRanking.Order(), items: []).isEmpty)
    }

    func testNamesDifferingAfterSpacedDashStaySeparate() {
        XCTAssertNotEqual(
            CatalogMerge.matchKey(title: "Nights - Remix", artist: "Frank Ocean"),
            CatalogMerge.matchKey(title: "Nights", artist: "Frank Ocean"))
        XCTAssertNotEqual(
            CatalogMerge.matchKey(title: "Symphony - Part 1", artist: "Artist"),
            CatalogMerge.matchKey(title: "Symphony - Part 2", artist: "Artist"))
        XCTAssertEqual(
            CatalogMerge.matchKey(title: "Get Lucky - Radio Edit", artist: "Daft Punk"),
            CatalogMerge.matchKey(title: "Get Lucky", artist: "Daft Punk"))
    }

    func testSuggestionTermIsEncodedOnce() {
        var components = URLComponents()
        components.queryItems = AppleSearchSuggestions.queryItems(for: "the weeknd", language: "en-US")
        let query = components.percentEncodedQuery ?? ""
        XCTAssertTrue(query.contains("term=the%20weeknd"), query)
        XCTAssertFalse(query.contains("%2520"), query)
    }

    func testBioLineBreaksBecomeRealNewlines() {
        let html = #"{"bio":"First.\u003Cbr>Second.\nThird."}"#
        XCTAssertEqual(AppleArtistPageFetch.parseBio(html), "First.\n\nSecond.\nThird.")
        let doubled = #"{"bio":"First.\\nSecond."}"#
        XCTAssertEqual(AppleArtistPageFetch.parseBio(doubled), "First.\nSecond.")
    }
    func testMixedCutStaysApartFromThePlainSong() {
        XCTAssertNotEqual(CatalogMerge.matchKey(title: "Pink + White (Mixed)", artist: "Frank Ocean"),
                          CatalogMerge.matchKey(title: "Pink + White", artist: "Frank Ocean"))
    }

    func testNumberedPartsStayApart() {
        XCTAssertNotEqual(CatalogMerge.matchKey(title: "Shine On You Crazy Diamond (Parts I-V)", artist: "Pink Floyd"),
                          CatalogMerge.matchKey(title: "Shine On You Crazy Diamond (Parts VI-IX)", artist: "Pink Floyd"))
        XCTAssertNotEqual(CatalogMerge.matchKey(title: "Symphony - Part 1 - Remastered", artist: "Artist"),
                          CatalogMerge.matchKey(title: "Symphony - Part 2 - Remastered", artist: "Artist"))
        XCTAssertNotEqual(CatalogMerge.matchKey(title: "Song (Pt. 2)", artist: "Artist"),
                          CatalogMerge.matchKey(title: "Song", artist: "Artist"))
    }

    func testSearchErrorsReadPlainly() {
        let shown = [SearchError.badStatus(503), .malformed("itunes lookup"), .timedOut, .unavailable("Apple Music")]
            .map { $0.errorDescription ?? "" }
        for text in shown {
            XCTAssertFalse(text.contains("HTTP") || text.contains("503") || text.contains("itunes") || text.contains("Unexpected"), text)
            XCTAssertTrue(text.hasSuffix("."), text)
            XCTAssertEqual(text.first?.isUppercase, true, text)
        }
    }

    func testAccentsAndApostrophesKeepOneSong() {
        XCTAssertEqual(CatalogMerge.matchKey(title: "Halo", artist: "Beyoncé"), CatalogMerge.matchKey(title: "Halo", artist: "Beyonce"))
        XCTAssertEqual(CatalogMerge.matchKey(title: "Don\u{2019}t Stop Me Now", artist: "Queen"),
                       CatalogMerge.matchKey(title: "Dont Stop Me Now", artist: "Queen"))
        XCTAssertEqual(CatalogMerge.matchKey(title: "Café", artist: "X"), CatalogMerge.matchKey(title: "Cafe", artist: "X"))
        XCTAssertNotEqual(CatalogMerge.matchKey(title: "がく", artist: "X"), CatalogMerge.matchKey(title: "かく", artist: "X"))
    }

    func testCatalogRowTakesTheAlbumArtist() {
        let entry: [String: Any] = ["trackId": 1, "trackName": "Song", "artistName": "A & B",
                                    "collectionArtistName": "A", "collectionName": "Album",
                                    "previewUrl": "https://example.com/1.m4a"]
        XCTAssertEqual(ITunesProvider.item(from: entry)?.albumArtistName, "A")
        var solo = entry
        solo["collectionArtistName"] = nil
        XCTAssertEqual(ITunesProvider.item(from: solo)?.albumArtistName, "A & B")
    }

    func testSinglesAndEPsAreKnownByTheirName() {
        XCTAssertEqual(ITunesProvider.collectionType(title: "Song - Single", declared: "Album"), "Single")
        XCTAssertEqual(ITunesProvider.collectionType(title: "Songs - EP", declared: "Album"), "EP")
        XCTAssertEqual(ITunesProvider.collectionType(title: "Record", declared: "Album"), "Album")
    }

    func testFailedArtistPageKeepsTheSavedOne() {
        var saved = AppleArtistPage()
        saved.bannerURL = URL(string: "https://example.com/banner.jpg")
        var bioOnly = AppleArtistPage()
        bioOnly.bio = "From a module"
        XCTAssertEqual(AppleArtistPageFetch.kept(old: saved, new: bioOnly, scraped: false)?.bannerURL, saved.bannerURL)
        XCTAssertEqual(AppleArtistPageFetch.kept(old: nil, new: bioOnly, scraped: false)?.bio, "From a module")
    }

    func testBornLineStaysInsideOneSentence() {
        var page = AppleArtistPage()
        page.bio = "Born Jane Doe in Chicago, she moved to Paris in 2001."
        XCTAssertNil(page.bornFacts.from)
        page.bio = "Born Aubrey Drake Graham in Toronto in 1986, he started acting."
        XCTAssertEqual(page.bornFacts.from, "Toronto")
        XCTAssertEqual(page.bornFacts.born, "1986")
    }

    func testNullBackdropFallsBackToTheArtistImage() {
        let json = #"{"data":[{"data":{"sections":[{"id":"ArtistDetailHeader - a","items":[{"colorBackdropArtwork":null,"#
            + #""artwork":{"dictionary":{"url":"https://is1-ssl.mzstatic.com/image/thumb/a/{w}x{h}{c}.{f}"}}}]}]}}]}"#
        let html = #"<script type="application/json" id="serialized-server-data">"# + json + "</script>"
        XCTAssertNotNil(AppleArtistPageFetch.headerBackdrop(html))
    }

    func testUnpluggedTakeSitsBelowThePlainSong() {
        let order = SearchService.demoteVariants([song("Layla (Unplugged)", "Eric Clapton"), song("Layla", "Eric Clapton")])
        XCTAssertEqual(order.map(\.title), ["Layla", "Layla (Unplugged)"])
    }

    func testNightcoreTakeIsItsOwnRow() {
        XCTAssertNotEqual(CatalogMerge.matchKey(title: "Song (Nightcore)", artist: "Artist"),
                          CatalogMerge.matchKey(title: "Song", artist: "Artist"))
    }

    func testCatalogSongKeepsExplicitDiscAndTrack() {
        let entry: [String: Any] = ["trackId": 1, "trackName": "Song", "artistName": "A", "collectionName": "Album",
                                    "previewUrl": "https://example.com/1.m4a", "trackExplicitness": "explicit",
                                    "discNumber": 2, "trackNumber": 7]
        let item = ITunesProvider.item(from: entry)
        XCTAssertEqual(item?.isExplicit, true)
        XCTAssertEqual(item?.discNumber, 2)
        XCTAssertEqual(item?.trackNumber, 7)
    }

    func testArtistPageFieldsReadOnlyTheirOwnValue() {
        XCTAssertEqual(AppleArtistPageFetch.parseBio(#"{"bio":"Hi \ud83d\ude00"}"#), "Hi \u{1F600}")
        let noLogo = #"{"artistLogo":null,"circleArtwork":{"dictionary":{"url":"https://a.example/{w}x{h}.jpg","height":5}}}"#
        XCTAssertNil(AppleArtistPageFetch.parseArtistLogo(noLogo).template)
        XCTAssertEqual(AppleArtistPageFetch.parseGenres(#"{"genre":["Pop","R&B/Soul"],"x":1}"#), ["Pop", "R&B/Soul"])
    }

    func testSongWordsAreNotErased() {
        XCTAssertNotEqual(CatalogMerge.matchKey(title: "Video Games", artist: "Lana Del Rey"),
                          CatalogMerge.matchKey(title: "Games", artist: "Lana Del Rey"))
        XCTAssertNotEqual(CatalogMerge.matchKey(title: "Stereo Love", artist: "Edward Maya"),
                          CatalogMerge.matchKey(title: "Love", artist: "Edward Maya"))
        XCTAssertEqual(CatalogMerge.matchKey(title: "Video Games Official Music Video", artist: "Lana Del Rey"),
                       CatalogMerge.matchKey(title: "Video Games", artist: "Lana Del Rey"))
    }

    func testSymbolTitlesAndWordOnlyNamesStayApart() {
        XCTAssertNotEqual(CatalogMerge.matchKey(title: "+", artist: "Ed Sheeran"), CatalogMerge.matchKey(title: "\u{F7}", artist: "Ed Sheeran"))
        XCTAssertNotEqual(CatalogMerge.matchKey(title: "(Untitled)", artist: "X"), CatalogMerge.matchKey(title: "?", artist: "X"))
        XCTAssertNotEqual(CatalogMerge.matchKey(title: "Song", artist: "The The"), CatalogMerge.matchKey(title: "Song", artist: "A"))
    }

    func testRankedAlbumKeepsTheWholeArtistName() {
        let item = AppleSearchRanking.CatalogItem(kind: "album", id: "1", title: "IGOR", subtitle: "Tyler, The Creator",
                                                  artworkURL: nil, url: nil, key: "igor|tyler", isExplicit: true)
        XCTAssertEqual(SearchService.shared.album(for: item).artistName, "Tyler, The Creator")
    }

    func testGoToAlbumPicksTheSongsOwnEdition() {
        var track = song("Style", "Taylor Swift")
        track.albumTitle = "1989 (Deluxe Edition)"
        let standard = OnlineAlbum(provider: .itunes, albumID: "1", title: "1989", artistName: "Taylor Swift",
                                   artworkURL: nil, trackCount: nil, year: nil)
        let deluxe = OnlineAlbum(provider: .itunes, albumID: "2", title: "1989 (Deluxe Edition)", artistName: "Taylor Swift",
                                 artworkURL: nil, trackCount: nil, year: nil)
        XCTAssertEqual(CatalogMerge.album(for: track, in: [standard, deluxe])?.albumID, "2")
    }

    func testTwoYouTubeModulesAreTwoSources() {
        let merged = CatalogMerge.merge([moduleRow("youtube-music-direct"), moduleRow("ytm-instant")])
        XCTAssertEqual(merged.rows.count, 1)
        XCTAssertEqual(merged.alternates.values.first?.count, 1)
    }

    func testDeluxeAndStandardAlbumsBothShow() {
        func album(_ id: String, _ title: String) -> OnlineAlbum {
            OnlineAlbum(provider: .itunes, albumID: id, title: title, artistName: "The Beatles",
                        artworkURL: nil, trackCount: nil, year: nil)
        }
        let shown = SearchService.mergeAlbums([album("1", "Abbey Road"), album("2", "Abbey Road (Deluxe Edition)"),
                                               album("3", "Abbey Road")], query: "abbey road")
        XCTAssertEqual(shown.map(\.albumID), ["1", "2"])
    }

    func testEmptyArtistPageIsNotCountedAsLoaded() {
        XCTAssertNil(AppleArtistPageFetch.kept(old: nil, new: AppleArtistPage(), scraped: false))
        var facts = AppleArtistPage()
        facts.origin = "Toronto"
        XCTAssertEqual(AppleArtistPageFetch.kept(old: nil, new: facts, scraped: false)?.origin, "Toronto")
    }

    func testApplesChosenReleaseLeadsEvenWhenSearchAlsoFoundIt() {
        let ranked = catalogRow(.itunes, "2")
        let searched = [catalogRow(.itunes, "1"), catalogRow(.itunes, "2")]
        let rows = CatalogMerge.merge(SearchService.appleFirst([ranked], searched)).rows
        XCTAssertEqual(rows.map(\.id), [ranked.id])
    }

    private func rankedAlbum(_ id: String, _ title: String, _ subtitle: String, explicit: Bool) -> AppleSearchRanking.CatalogItem {
        AppleSearchRanking.CatalogItem(kind: "album", id: id, title: title, subtitle: subtitle, artworkURL: nil, url: nil,
                                       key: CatalogMerge.matchKey(title: title, artist: AppleSearchRanking.artist(from: subtitle)),
                                       isExplicit: explicit)
    }

    private func albums(in rows: [SearchService.SearchRow]) -> [OnlineAlbum] {
        rows.compactMap { row in
            if case .album(let album) = row { return album }
            return nil
        }
    }

    func testRankedAlbumShowsWithoutASearchMatch() {
        let rows = SearchService.buildRows(ranked: [rankedAlbum("5", "After Hours", "Album \u{00B7} The Weeknd", explicit: false)],
                                           songs: [], albums: [])
        XCTAssertEqual(albums(in: rows).map(\.albumID), ["5"])
        XCTAssertEqual(albums(in: rows).first?.artistName, "The Weeknd")
    }

    func testExplicitRankedAlbumOpensItsOwnRelease() {
        let clean = OnlineAlbum(provider: .itunes, albumID: "1", title: "MUSIC", artistName: "Playboi Carti",
                                artworkURL: nil, trackCount: nil, year: nil)
        let rows = SearchService.buildRows(ranked: [rankedAlbum("2", "MUSIC", "Playboi Carti", explicit: true)],
                                           songs: [], albums: [clean])
        XCTAssertEqual(albums(in: rows).map(\.albumID), ["2"])
    }

    func testOneFailureAfterARestDoesNotRestTheSourceAgain() {
        let start = Date(timeIntervalSince1970: 1000)
        var health = ProviderHealth()
        for _ in 0..<ProviderHealth.failuresBeforeBench { health.recordFailure("network", at: start) }
        XCTAssertTrue(health.isBenched(at: start))
        let later = start.addingTimeInterval(ProviderHealth.benchSeconds + 1)
        health.recordFailure("network", at: later)
        XCTAssertFalse(health.isBenched(at: later))
    }

    func testSavedNoteWaitsForTheRoundToFail() {
        XCTAssertFalse(SearchService.showsSavedNote(roundFinished: false, liveIsEmpty: true, usedSaved: true))
        XCTAssertFalse(SearchService.showsSavedNote(roundFinished: true, liveIsEmpty: true, usedSaved: false))
        XCTAssertTrue(SearchService.showsSavedNote(roundFinished: true, liveIsEmpty: true, usedSaved: true))
    }

    func testPartialPaintKeepsSavedRankedRows() {
        let artist = AppleSearchRanking.CatalogItem(kind: "artist", id: "9", title: "Frank Ocean", subtitle: "Artist",
                                                    artworkURL: nil, url: nil, key: "frank ocean", isExplicit: false)
        let saved = SearchService.SearchSnapshot(results: [:], albums: [], ranked: [artist])
        let live = SearchService.SearchSnapshot(results: [.itunes: [catalogRow(.itunes, "1")]])
        XCTAssertEqual(live.filling(from: saved).ranked.map(\.id), ["9"])
    }

    func testFailedAlbumSearchKeepsSavedAlbums() {
        let album = OnlineAlbum(provider: .itunes, albumID: "1", title: "Blonde", artistName: "Frank Ocean",
                                artworkURL: nil, trackCount: nil, year: nil)
        let saved = SearchService.SearchSnapshot(results: [:], albums: [album])
        XCTAssertEqual(SearchService.SearchSnapshot(results: [:], albums: nil).filling(from: saved).albums?.map(\.albumID), ["1"])
        XCTAssertEqual(SearchService.SearchSnapshot(results: [:], albums: []).filling(from: saved).albums?.count, 0)
    }

    func testArtworkGrowsTheLastSizeAndKeepsAQualitySuffix() {
        XCTAssertEqual(SearchHTTP.artworkSized("https://is1-ssl.mzstatic.com/image/thumb/a/b.jpg/296x296cc-60.jpg", to: 1400)?.absoluteString,
                       "https://is1-ssl.mzstatic.com/image/thumb/a/b.jpg/1400x1400cc-60.jpg")
        XCTAssertEqual(SearchHTTP.artworkSized("https://x.example/11x22bb.jpg/asset/296x296bb.jpg", to: 1400)?.absoluteString,
                       "https://x.example/11x22bb.jpg/asset/1400x1400bb.jpg")
    }

    func testFullCopyPlaysBeforeAPreviewRow() {
        let preview = catalogRow(.itunes, "1")
        let full = moduleRow("youtube-music-direct")
        XCTAssertEqual(CatalogMerge.audioOrder([preview, full]).first?.id, full.id)
    }

    func testModuleSourceShowsTheModulesName() {
        XCTAssertEqual(MediaItem.moduleLabel("lyrics-x", names: ["lyrics-x": "Lyrics X"]), "Lyrics X")
        XCTAssertEqual(MediaItem.moduleLabel("ytm-instant", names: ["ytm-instant": "YTM Instant"]), "YouTube Music")
        XCTAssertEqual(MediaItem.moduleLabel("gone", names: [:]), "gone")
    }
}
