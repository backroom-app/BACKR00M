import XCTest
@testable import Backroom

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
            source: .localFile(fileURL: Self.looseFile())
        )
    }

    private static func looseFile() -> URL {
        DatabaseStore.folder.appendingPathComponent("\(UUID().uuidString).m4a")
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

    func testDiscWithoutAlbumArtistTagJoinsItsAlbum() {
        var disc1 = item(artist: "Artist", albumArtist: "Artist", album: "16*29")
        disc1.discNumber = 1
        var disc2 = item(artist: "Guest", albumArtist: nil, album: "16*29")
        disc2.discNumber = 2
        let albums = MediaLibrary.group(intoAlbums: [disc1, disc2])
        XCTAssertEqual(albums.count, 1)
    }

    func testSameTitleDifferentArtistWithoutAlbumArtistTagStaysSeparate() {
        let tagged = item(artist: "Queen", albumArtist: "Queen", album: "Greatest Hits")
        let untagged = item(artist: "ABBA", albumArtist: nil, album: "Greatest Hits")
        let albums = MediaLibrary.group(intoAlbums: [tagged, untagged])
        XCTAssertEqual(albums.count, 2)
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

    // MARK: - Comma-joined artist credits

    private let known: Set<String> = ["playboi carti", "lil uzi vert"]

    func testFeaturesCollapseToKnownLeadArtist() {
        XCTAssertEqual(ArtistCredits.primary("Playboi Carti, Lil Uzi Vert", known: known), "Playboi Carti")
        XCTAssertEqual(ArtistCredits.primary("Playboi Carti, Kanye West, Ty Dolla Sign", known: known), "Playboi Carti")
        XCTAssertEqual(ArtistCredits.primary("Lil Uzi Vert", known: known), "Lil Uzi Vert")
    }

    func testCommaNamesStayWhole() {
        XCTAssertEqual(ArtistCredits.primary("Tyler, The Creator", known: known), "Tyler, The Creator")
        XCTAssertEqual(ArtistCredits.primary("Earth, Wind & Fire", known: known), "Earth, Wind & Fire")
    }

    func testCollabCreditListsEveryArtist() {
        XCTAssertEqual(ArtistCredits.names("Playboi Carti, Lil Uzi Vert", known: known),
                       ["Playboi Carti", "Lil Uzi Vert"])
        XCTAssertEqual(ArtistCredits.names("Lil Uzi Vert", known: known), ["Lil Uzi Vert"])
        XCTAssertEqual(ArtistCredits.names("Tyler, The Creator", known: known), ["Tyler, The Creator"])
    }

    func testAlbumKeyIgnoresFeatureCredit() {
        ArtistCredits.learn(from: [creditItem("Playboi Carti"), creditItem("Playboi Carti, Drake")])
        XCTAssertEqual(ArtworkStore.albumKey(for: creditItem("Playboi Carti, Drake")),
                       ArtworkStore.albumKey(for: creditItem("Playboi Carti")))
        XCTAssertEqual(creditItem("Playboi Carti, Drake").libraryArtist, "Playboi Carti")
    }

    func testCreditSplitSurvivesLaterPartialLearn() {
        ArtistCredits.learn(from: [creditItem("Playboi Carti")])
        ArtistCredits.learn(from: [creditItem("Lil Uzi Vert")])
        XCTAssertEqual(creditItem("Playboi Carti, Drake").libraryArtist, "Playboi Carti")
    }

    private func foldered(_ path: String, album: String, artist: String) -> MediaItem {
        MediaItem(id: UUID().uuidString, title: "Song", artistName: artist, albumTitle: album,
                  albumArtistName: artist, duration: 180, artworkURL: nil,
                  source: .localFile(fileURL: DatabaseStore.folder.appendingPathComponent(path)))
    }

    func testMergedFolderTracksGroupTogether() {
        let a = foldered("A/Album1/x.m4a", album: "Album1", artist: "A")
        let b = foldered("B/Album2/y.m4a", album: "Album2", artist: "B")
        let merged = DatabaseStore.TagOverride(albumTitle: "Merged", albumArtistName: "Various")
        let keyA = DatabaseStore.overrideKey(for: a)
        let keyB = DatabaseStore.overrideKey(for: b)
        DatabaseStore.writeTagOverridesFile([keyA: merged, keyB: merged])
        defer { DatabaseStore.writeTagOverridesFile([keyA: nil, keyB: nil]) }
        XCTAssertEqual(MediaLibrary.groupingKey(for: a), MediaLibrary.groupingKey(for: b))
    }

    func testFolderTracksWithSameTagsStayApart() {
        let a = foldered("A/Album1/x.m4a", album: "Same", artist: "Same")
        let b = foldered("B/Album2/y.m4a", album: "Same", artist: "Same")
        XCTAssertNotEqual(MediaLibrary.groupingKey(for: a), MediaLibrary.groupingKey(for: b))
    }

    func testGuestCreditTracksJoinTheirBaseAlbum() {
        let base = "Playboi Carti, Lil Uzi Vert"
        var tracks: [MediaItem] = []
        for n in 1...21 {
            var t = foldered("\(base)/16_29/\(n).m4a", album: "16*29", artist: base)
            t.discNumber = n <= 15 ? 1 : 2
            tracks.append(t)
        }
        for guest in ["Chief Keef", "Gunna", "Travis Scott", "Young Thug"] {
            let credit = "\(base), \(guest)"
            tracks.append(foldered("\(credit)/16_29/1-01.m4a", album: "16*29", artist: credit))
        }
        let albums = MediaLibrary.group(intoAlbums: tracks)
        XCTAssertEqual(albums.count, 1)
    }

    func testSameTitleNonPrefixCreditsStaySeparate() {
        let solo = foldered("Lil Uzi Vert/16_29/a.m4a", album: "16*29", artist: "Lil Uzi Vert")
        let duo = foldered("Playboi Carti, Lil Uzi Vert/16_29/b.m4a", album: "16*29",
                           artist: "Playboi Carti, Lil Uzi Vert")
        let albums = MediaLibrary.group(intoAlbums: [solo, duo])
        XCTAssertEqual(albums.count, 2)
    }

    func testDiscsInDifferentFoldersOfOneAlbumShowAsOneAlbum() {
        var disc1 = foldered("Playboi Carti/2016-2018/1-01.m4a", album: "16*29", artist: "Playboi Carti")
        disc1.discNumber = 1
        var disc2 = foldered("Playboi Carti/2020-2023/2-01.m4a", album: "16*29", artist: "Playboi Carti")
        disc2.discNumber = 2
        let albums = MediaLibrary.group(intoAlbums: [disc1, disc2])
        XCTAssertEqual(albums.count, 1)
        XCTAssertEqual(albums.first?.title, "16*29")
        XCTAssertEqual(albums.first?.tracks.count, 2)
    }

    func testAlbumShowsEveryAlbumArtist() {
        ArtistCredits.learn(from: [creditItem("Playboi Carti"), creditItem("Lil Uzi Vert")])
        let tracks = [
            item(artist: "Playboi Carti, Lil Uzi Vert", albumArtist: "Playboi Carti, Lil Uzi Vert", album: "16*29"),
            item(artist: "Playboi Carti, Lil Uzi Vert", albumArtist: "Playboi Carti, Lil Uzi Vert", album: "16*29"),
        ]
        let albums = MediaLibrary.group(intoAlbums: tracks)
        XCTAssertEqual(albums.first?.artistName, "Playboi Carti, Lil Uzi Vert")
    }

    func testSongArtistHiddenWhenSameArtistsAsAlbumInAnyOrder() {
        let track = item(artist: "Lil Uzi Vert, Playboi Carti", albumArtist: nil, album: "16*29")
        let song = AlbumPresentation.makeSong(from: track, index: 0, albumArtists: "Playboi Carti, Lil Uzi Vert")
        XCTAssertNil(song.artists)
    }

    func testSongArtistHiddenWhenFeatureCreditMatchesAlbumArtists() {
        let track = item(artist: "Playboi Carti feat. Lil Uzi Vert", albumArtist: nil, album: "16*29")
        let song = AlbumPresentation.makeSong(from: track, index: 0, albumArtists: "Playboi Carti, Lil Uzi Vert")
        XCTAssertNil(song.artists)
    }

    func testSongArtistHiddenWhenAmpersandAlbumArtistsMatchCommaSongArtist() {
        let track = item(artist: "Playboi Carti, Lil Uzi Vert", albumArtist: nil, album: "16*29")
        let song = AlbumPresentation.makeSong(from: track, index: 0, albumArtists: "Playboi Carti & Lil Uzi Vert")
        XCTAssertNil(song.artists)
    }

    private func songRow(title: String, artist: String, albumArtists: String) -> Song {
        let track = MediaItem(id: UUID().uuidString, title: title, artistName: artist,
                              albumTitle: "Album", albumArtistName: albumArtists,
                              duration: 180, artworkURL: nil,
                              source: .localFile(fileURL: URL(fileURLWithPath: "/tmp/x.m4a")))
        return AlbumPresentation.makeSong(from: track, index: 0, albumArtists: albumArtists)
    }

    func testSongRowHasNoArtistLineWhenArtistsMatchAlbumWithoutFeat() {
        let song = songRow(title: "Song", artist: "Playboi Carti, Lil Uzi Vert",
                           albumArtists: "Playboi Carti, Lil Uzi Vert")
        XCTAssertNil(song.artists)
        XCTAssertEqual(song.title, "Song")
    }

    func testSongRowShowsOnlyFeatWhenTitleFeatIsExtraArtist() {
        let song = songRow(title: "Song (feat. Drake)", artist: "Playboi Carti, Lil Uzi Vert",
                           albumArtists: "Playboi Carti, Lil Uzi Vert")
        XCTAssertEqual(song.artists, "Drake")
        XCTAssertEqual(song.title, "Song")
    }

    func testSongRowHasNoArtistLineWhenTitleFeatIsAlreadyAlbumArtist() {
        let song = songRow(title: "Song (feat. Lil Uzi Vert)", artist: "Playboi Carti, Lil Uzi Vert",
                           albumArtists: "Playboi Carti, Lil Uzi Vert")
        XCTAssertNil(song.artists)
        XCTAssertEqual(song.title, "Song")
    }

    func testSongRowShowsOnlyNonAlbumArtistForRealLetsGoUpTags() {
        let song = songRow(title: "Let's Go Up (feat. Young Thug)",
                           artist: "Playboi Carti, Lil Uzi Vert, Young Thug",
                           albumArtists: "Playboi Carti, Lil Uzi Vert")
        XCTAssertEqual(song.artists, "Young Thug")
        XCTAssertEqual(song.title, "Let's Go Up")
    }

    func testSongRowShowsOnlyNonAlbumArtistFromCommaListWithoutTitleFeat() {
        let song = songRow(title: "Rocket", artist: "Playboi Carti, Lil Uzi Vert, Young Thug",
                           albumArtists: "Playboi Carti, Lil Uzi Vert")
        XCTAssertEqual(song.artists, "Young Thug")
        XCTAssertEqual(song.title, "Rocket")
    }

    func testSongRowShowsOnlyNonAlbumArtistFromSemicolonAndFeatCredit() {
        let song = songRow(title: "Rocket", artist: "Playboi Carti; Lil Uzi Vert feat. Young Thug",
                           albumArtists: "Playboi Carti, Lil Uzi Vert")
        XCTAssertEqual(song.artists, "Young Thug")
    }

    func testSongRowComparesAlbumArtistsIgnoringCaseAndSpaces() {
        let song = songRow(title: "Rocket (ft. Gunna)", artist: "Playboi Carti, Lil  Uzi Vert x Young Thug",
                           albumArtists: "playboi carti & LIL UZI VERT")
        XCTAssertEqual(song.artists, "Young Thug, Gunna")
        XCTAssertEqual(song.title, "Rocket")
    }

    func testCachedAndScannedRowsForOneFileGroupToOneSong() {
        let path = "/tmp/amr-same-file/Album/a.m4a"
        let fileURL = URL(fileURLWithPath: path)
        let cached = MediaItem(id: "local.\(path)", title: "Song", artistName: "Artist",
                               albumTitle: "Album", albumArtistName: "Artist", duration: 180,
                               artworkURL: nil, source: .localFile(fileURL: fileURL))
        let scanned = MediaItem(id: UUID().uuidString, title: "Song", artistName: "Artist",
                                albumTitle: "Album", albumArtistName: "Artist", duration: 180,
                                artworkURL: nil, source: .localFile(fileURL: fileURL))
        let merged = LibraryScanner.mergingProgress([cached], with: [scanned])
        let songs = MediaLibrary.group(intoAlbums: merged).flatMap(\.tracks)
        XCTAssertEqual(songs.count, 1)
    }

    private func creditItem(_ credit: String) -> MediaItem {
        MediaItem(id: UUID().uuidString, title: "S", artistName: credit, albumTitle: "Album",
                  albumArtistName: credit, duration: 1, artworkURL: nil,
                  source: .localFile(fileURL: URL(fileURLWithPath: "/tmp/x.mp3")))
    }

    private func track(_ title: String, disc: Int?, number: Int?, path: String? = nil) -> MediaItem {
        let file = path.map { URL(fileURLWithPath: $0) } ?? Self.looseFile()
        var t = MediaItem(id: title, title: title, artistName: "Artist", albumTitle: "Album", albumArtistName: "Artist",
                          duration: 180, artworkURL: nil, source: .localFile(fileURL: file))
        t.discNumber = disc
        t.trackNumber = number
        return t
    }

    func testUnnumberedTracksPlayInTitleOrder() {
        let album = MediaLibrary.group(intoAlbums: [track("A", disc: 1, number: nil), track("B", disc: 1, number: nil)])
        XCTAssertEqual(album.first?.tracks.map(\.title), ["A", "B"])
    }

    func testTrackWithoutADiscNumberSortsAsDiscOne() {
        let album = MediaLibrary.group(intoAlbums: [track("Two", disc: nil, number: 2), track("One", disc: 1, number: 1)])
        XCTAssertEqual(album.first?.tracks.map(\.title), ["One", "Two"])
    }

    func testNumberedTracksComeBeforeUnnumberedOnes() {
        let album = MediaLibrary.group(intoAlbums: [track("Z", disc: 1, number: nil), track("Y", disc: 1, number: 3)])
        XCTAssertEqual(album.first?.tracks.map(\.title), ["Y", "Z"])
    }

    func testUntaggedDiscTwoInAnotherArtistsFolderKeepsItsOwnArtist() {
        let documents = DatabaseStore.folder.path
        var queen = item(artist: "Queen", albumArtist: "Queen", album: "Greatest Hits")
        queen.source = .localFile(fileURL: URL(fileURLWithPath: documents + "/Queen/Greatest Hits/01.m4a"))
        queen.discNumber = 1
        var abba = item(artist: "ABBA", albumArtist: nil, album: "Greatest Hits")
        abba.source = .localFile(fileURL: URL(fileURLWithPath: documents + "/ABBA/Greatest Hits/01.m4a"))
        abba.discNumber = 2
        let filled = MediaLibrary.fillingAlbumArtist([queen, abba])
        XCTAssertNil(filled[1].albumArtistName)
    }

    func testUntaggedDiscTwoInItsOwnDiscFolderJoinsItsAlbum() {
        let documents = DatabaseStore.folder.path
        var first = item(artist: "Artist", albumArtist: "Artist", album: "16*29")
        first.source = .localFile(fileURL: URL(fileURLWithPath: documents + "/Artist/16*29/CD1/01.m4a"))
        first.discNumber = 1
        var second = item(artist: "Guest", albumArtist: nil, album: "16*29")
        second.source = .localFile(fileURL: URL(fileURLWithPath: documents + "/Artist/16*29/CD2/01.m4a"))
        second.discNumber = 2
        XCTAssertEqual(MediaLibrary.fillingAlbumArtist([first, second])[1].albumArtistName, "Artist")
    }

    func testAlbumWhoseSongsHaveNoArtistShowsUnknownArtist() {
        let root = DatabaseStore.folder.path
        var first = track("One", disc: 1, number: 1, path: root + "/one.m4a")
        var second = track("Two", disc: 1, number: 2, path: root + "/two.m4a")
        first.artistName = ""
        first.albumArtistName = nil
        second.artistName = ""
        second.albumArtistName = nil
        XCTAssertEqual(MediaLibrary.group(intoAlbums: [first, second]).first?.artistName, MediaItem.unknownArtist)
    }

    func testChosenAlbumViewDiscCoverShowsOnACollabAlbum() throws {
        let credit = "Playboi Carti, Lil Uzi Vert"
        let first = try XCTUnwrap(URL(string: "https://example.com/disc1.jpg"))
        let second = try XCTUnwrap(URL(string: "https://example.com/disc2.jpg"))
        var tracks: [MediaItem] = []
        for (disc, art) in [(1, first), (1, first), (2, second)] {
            var t = item(artist: credit, albumArtist: credit, album: "Disc Cover Test")
            t.discNumber = disc
            t.artworkURL = art
            tracks.append(t)
        }
        let key = try XCTUnwrap(ArtworkStore.albumKey(for: tracks[0]))
        let albums = MediaLibrary.group(intoAlbums: tracks, viewDiscs: [key: 2])
        XCTAssertEqual(albums.count, 1)
        XCTAssertEqual(albums.first?.artworkURL, second)
    }

    func testGroupingDoesNotDependOnTheOrderSongsArriveIn() throws {
        var songs: [MediaItem] = []
        for (number, artist, art) in [(1, "Beta Band", "b.jpg"), (2, "Alpha Band", "a.jpg")] {
            var t = foldered("Order Tie Folder/Order Tie/\(number).m4a", album: "Order Tie", artist: artist)
            t.albumArtistName = nil
            t.trackNumber = number
            t.artworkURL = URL(string: "https://example.com/\(art)")
            songs.append(t)
        }
        for artist in ["Gamma", "Delta"] {
            songs.append(item(artist: artist, albumArtist: artist, album: "Same Title"))
        }
        let forward = MediaLibrary.group(intoAlbums: songs)
        let backward = MediaLibrary.group(intoAlbums: songs.reversed())
        XCTAssertEqual(forward.map(\.id), backward.map(\.id))
        XCTAssertEqual(forward.map(\.artistName), backward.map(\.artistName))
        XCTAssertEqual(forward.map(\.artworkURL), backward.map(\.artworkURL))
        XCTAssertEqual(forward.first { $0.title == "Order Tie" }?.artistName, "Beta Band, Alpha Band")
    }

    private func file(_ path: String) -> MediaItem {
        MediaItem(id: UUID().uuidString, title: "Song", artistName: "Artist", albumTitle: nil,
                  albumArtistName: nil, duration: 180, artworkURL: nil,
                  source: .localFile(fileURL: URL(fileURLWithPath: path)))
    }

    func testFolderNamesComeOnlyFromInsideTheMusicFolderWhateverItsSpelling() {
        let root = DatabaseStore.folder.path
        let spellings = [root, DatabaseStore.canonicalLocalPath(root)]
        for base in spellings {
            XCTAssertNil(MediaLibrary.folderAlbumName(for: file(base + "/loose.m4a")), base)
            XCTAssertEqual(MediaLibrary.folderAlbumName(for: file(base + "/Album/a.m4a")), "Album", base)
            XCTAssertNil(MediaLibrary.folderAlbumArtist(for: file(base + "/Album/a.m4a")), base)
            XCTAssertEqual(MediaLibrary.folderAlbumArtist(for: file(base + "/Artist/Album/a.m4a")), "Artist", base)
        }
        XCTAssertNil(MediaLibrary.folderAlbumName(for: file("/tmp/elsewhere/a.m4a")))
        XCTAssertNil(MediaLibrary.folderAlbumArtist(for: file("/tmp/elsewhere/deeper/a.m4a")))
    }

    func testRenamingAnUntaggedSongKeepsItInItsFolderAlbum() {
        var song = foldered("Some Artist/Untagged Folder/a.m4a", album: "", artist: "Some Artist")
        song.albumTitle = nil
        let renamed = DatabaseStore.TagOverride(title: "New Name", albumTitle: "")
        XCTAssertEqual(MediaLibrary.groupingKey(for: song, override: renamed),
                       MediaLibrary.groupingKey(for: song, override: nil))
    }

    private func streamed(_ title: String, album: String, disc: Int, number: Int) -> MediaItem {
        let id = "twin-\(UUID().uuidString)"
        var t = MediaItem(id: id, title: title, artistName: "Twin Artist", albumTitle: album,
                          albumArtistName: "Twin Artist", duration: 180, artworkURL: nil,
                          source: .catalogTrack(provider: "test", trackID: id,
                                                streamURL: URL(fileURLWithPath: "/dev/null")))
        t.discNumber = disc
        t.trackNumber = number
        return t
    }

    private func downloaded(_ title: String, album: String, disc: Int, number: Int) -> MediaItem {
        var t = foldered("Twin Artist/\(album)/\(disc)-\(number).m4a", album: album, artist: "Twin Artist")
        t.title = title
        t.discNumber = disc
        t.trackNumber = number
        return t
    }

    func testStreamedSongWithTheSameTitleOnAnotherDiscIsNotLostWhenFolded() {
        let tracks = [
            downloaded("Intro", album: "Twin Album", disc: 1, number: 1),
            downloaded("Song", album: "Twin Album", disc: 1, number: 2),
            streamed("Intro", album: "Twin Album", disc: 1, number: 1),
            streamed("Intro", album: "Twin Album", disc: 2, number: 1),
        ]
        let albums = MediaLibrary.group(intoAlbums: tracks)
        XCTAssertEqual(albums.count, 1)
        XCTAssertEqual(albums.first?.tracks.count, 3)
    }

    func testAlbumWithItsOwnFilesIsNotFoldedIntoATwin() {
        var mixedFile = item(artist: "Twin Artist", albumArtist: "Twin Artist", album: "Twin Mixed")
        mixedFile.title = "Song"
        let tracks = [
            downloaded("Song", album: "Twin Mixed", disc: 1, number: 1),
            mixedFile,
            streamed("Other", album: "Twin Mixed", disc: 1, number: 2),
        ]
        let songs = MediaLibrary.group(intoAlbums: tracks).flatMap(\.tracks).map(\.id)
        XCTAssertTrue(songs.contains(mixedFile.id))
    }

    func testCorrectedArtistTagStopsSplittingCreditsAtTheNextLibraryLoad() {
        ArtistCredits.relearn(from: [creditItem("Tyler"), creditItem("Other Band")])
        XCTAssertEqual(ArtistCredits.primary("Tyler, The Creator"), "Tyler")
        ArtistCredits.relearn(from: [creditItem("Tyler, The Creator"), creditItem("Other Band")])
        XCTAssertEqual(ArtistCredits.primary("Tyler, The Creator"), "Tyler, The Creator")
    }

    func testGroupingPartOfTheLibraryDoesNotTeachArtistNames() {
        ArtistCredits.relearn(from: [creditItem("Other Band")])
        _ = MediaLibrary.group(intoAlbums: [creditItem("Zed Solo")])
        XCTAssertEqual(ArtistCredits.primary("Zed Solo, Guest"), "Zed Solo, Guest")
    }
}
