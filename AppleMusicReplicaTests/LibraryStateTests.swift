import XCTest
@testable import Backroom

private final class WriteLog: @unchecked Sendable {
    private let lock = NSLock()
    private var stored: [(MediaItem, DatabaseStore.TagOverride?)] = []
    var edits: [(MediaItem, DatabaseStore.TagOverride?)] {
        lock.lock(); defer { lock.unlock() }
        return stored
    }
    func record(_ edits: [(MediaItem, DatabaseStore.TagOverride?)]) {
        lock.lock(); stored += edits; lock.unlock()
    }
}

@MainActor
final class LibraryStateTests: XCTestCase {
    private let log = WriteLog()

    private func song(_ album: String, _ artist: String, _ n: Int) -> MediaItem {
        let tag = album.replacingOccurrences(of: " ", with: "")
        let stream = URL(string: "https://example.com/state/\(tag)/\(n)")!
        return MediaItem(
            id: "library-state-\(tag)-\(n)",
            title: "\(album) Song \(n)",
            artistName: artist,
            albumTitle: album,
            albumArtistName: artist,
            duration: 200,
            artworkURL: nil,
            source: .catalogTrack(provider: "test", trackID: "state-\(tag)-\(n)", streamURL: stream),
            discNumber: 1,
            trackNumber: n
        )
    }

    private var tracks: [MediaItem] {
        (1...3).map { song("Zeta Alpha", "Probe Artist", $0) }
            + (1...3).map { song("Zeta Beta", "Probe Artist", $0) }
            + (1...3).map { song("Zeta Gamma", "Other Probe", $0) }
    }

    private func makeState() -> LibraryState {
        let log = log
        let state = LibraryState(writer: LibraryWriter(tags: { log.record($0) }, merge: { _, _, _ in }, favorite: { _, _ in }))
        state.apply(.albums(MediaLibrary.group(intoAlbums: tracks)))
        return state
    }

    private func albumID(_ state: LibraryState, titled title: String) throws -> String {
        try XCTUnwrap(state.albums.values.first { $0.title == title }?.id, "no album \(title)")
    }

    private func retitle(_ ids: [String], album: String) -> LibraryChange {
        var edits: [String: DatabaseStore.TagOverride?] = [:]
        for id in ids { edits[id] = DatabaseStore.TagOverride(albumTitle: album) }
        return .tags(edits)
    }

    func testTagEditShowsInSongAndAlbumInSameCall() throws {
        let state = makeState()
        let alpha = try albumID(state, titled: "Zeta Alpha")
        let songID = "library-state-ZetaAlpha-2"

        state.apply(.tags([songID: DatabaseStore.TagOverride(title: "Renamed Song")]))

        XCTAssertEqual(state.song(songID)?.title, "Renamed Song")
        let album = try XCTUnwrap(state.album(alpha))
        XCTAssertEqual(album.tracks.first { $0.id == songID }?.title, "Renamed Song")
        XCTAssertEqual(log.edits.count, 1)
        XCTAssertEqual(log.edits.first?.0.id, songID)
    }

    func testRenameAndMergeFollowToTheNewAlbum() throws {
        let state = makeState()
        let alpha = try albumID(state, titled: "Zeta Alpha")
        let beta = try albumID(state, titled: "Zeta Beta")

        state.apply(retitle((1...3).map { "library-state-ZetaAlpha-\($0)" }, album: "Zeta Deluxe"))
        let deluxe = state.resolve(alpha)
        XCTAssertNotEqual(deluxe, alpha)
        XCTAssertEqual(state.album(alpha)?.title, "Zeta Deluxe")
        XCTAssertEqual(state.album(alpha)?.tracks.count, 3)

        state.apply(retitle((1...3).map { "library-state-ZetaBeta-\($0)" }, album: "Zeta Deluxe"))
        XCTAssertEqual(state.resolve(beta), state.resolve(alpha))
        XCTAssertEqual(state.album(beta)?.tracks.count, 6)
        XCTAssertNil(state.albums[beta])
    }

    func testOnlyTheEditedAlbumVersionBumps() throws {
        let state = makeState()
        let alpha = try albumID(state, titled: "Zeta Alpha")
        let beta = try albumID(state, titled: "Zeta Beta")
        let gamma = try albumID(state, titled: "Zeta Gamma")
        let before = (state.version(of: alpha), state.version(of: beta), state.version(of: gamma), state.listVersion)

        state.apply(.tags(["library-state-ZetaAlpha-1": DatabaseStore.TagOverride(genre: "Probe Genre")]))

        XCTAssertEqual(state.version(of: alpha), before.0 + 1)
        XCTAssertEqual(state.version(of: beta), before.1)
        XCTAssertEqual(state.version(of: gamma), before.2)
        XCTAssertEqual(state.listVersion, before.3)
    }

    func testBackgroundRegroupKeepsFavoritesAndPlaylists() async throws {
        let state = makeState()
        let alpha = try albumID(state, titled: "Zeta Alpha")
        let favorite = "library-state-ZetaAlpha-1"
        let dropped = "library-state-ZetaGamma-3"
        state.apply(.favorite(try XCTUnwrap(state.song(favorite)), true))
        let playlist = UserPlaylist(id: UUID(), name: "Probe", items: [try XCTUnwrap(state.song(favorite)), try XCTUnwrap(state.song(dropped))],
                                    createdAt: Date(), updatedAt: Date())
        state.apply(.playlist(playlist))

        let edited = tracks
            .filter { $0.id != dropped }
            .map { $0.albumTitle == "Zeta Alpha" ? DatabaseStore.applyingFields(DatabaseStore.TagOverride(albumTitle: "Zeta Remaster"), to: $0) : $0 }
        let regrouped = await Work.background { MediaLibrary.group(intoAlbums: edited) }
        state.apply(.albums(regrouped))

        XCTAssertTrue(state.isFavorite(favorite))
        XCTAssertEqual(state.playlistSongs(playlist.id.uuidString).map(\.id), [favorite, dropped])
        XCTAssertEqual(state.song(favorite)?.albumTitle, "Zeta Remaster")
        XCTAssertNotNil(state.song(dropped))
        XCTAssertEqual(state.album(alpha)?.title, "Zeta Remaster")
        XCTAssertNotEqual(state.resolve(alpha), alpha)
    }

    func testMergeAndCoverUpdateTheAlbumAndItsSongs() throws {
        let state = makeState()
        let alpha = try albumID(state, titled: "Zeta Alpha")
        let beta = try albumID(state, titled: "Zeta Beta")
        let cover = URL(fileURLWithPath: "/tmp/library-state-cover.jpg")

        state.apply(.merge(albumIDs: [alpha, beta], title: "Zeta Together", artist: "Probe Artist"))
        XCTAssertEqual(state.resolve(alpha), state.resolve(beta))
        XCTAssertEqual(state.album(beta)?.title, "Zeta Together")
        XCTAssertEqual(state.album(alpha)?.tracks.count, 6)

        state.apply(.cover(albumID: alpha, cover))
        XCTAssertEqual(state.album(beta)?.artworkURL, cover)
        XCTAssertEqual(state.song("library-state-ZetaBeta-2")?.artworkURL, cover)
    }

    func testQueueKeepsStreamSongsOutsideTheLibrary() {
        let state = makeState()
        let stream = song("Zeta Elsewhere", "Stream Artist", 1)
        state.apply(.queue([stream, song("Zeta Alpha", "Probe Artist", 1)], position: 0))
        XCTAssertEqual(state.nowPlaying?.id, stream.id)
        XCTAssertEqual(state.queue.count, 2)
    }
}
