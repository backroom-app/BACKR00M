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
        let state = LibraryState(writer: LibraryWriter(tags: { log.record($0) }, merge: { _, _, _ in }, favorite: { _, _ in },
                                                       remember: { _ in }, unmerge: { _ in },
                                                       removePlaylistItem: { _, _ in }, playlistArtwork: { _, _ in },
                                                       renamePlaylist: { _, _ in }, deletePlaylist: { _ in }, reorderPlaylist: { _, _ in },
                                                       createPlaylist: { _, _ in }, addToPlaylist: { _, _ in }, moveBetweenPlaylists: { _, _, _ in },
                                                       playlistHistory: { _ in false }, restoreRows: { _ in }, deleteRows: { _ in }, rescan: {}))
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
        state.apply(.playlists([playlist]))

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

    func testContentVersionMovesOnlyWithTheLibrary() throws {
        let state = makeState()
        let start = state.contentVersion
        state.apply(.albums(MediaLibrary.group(intoAlbums: tracks)))
        state.apply(.queue([try XCTUnwrap(state.song("library-state-ZetaAlpha-1"))], position: 0))
        XCTAssertEqual(state.contentVersion, start)
        state.apply(.tags(["library-state-ZetaAlpha-1": DatabaseStore.TagOverride(genre: "Probe Genre")]))
        let edited = state.contentVersion
        XCTAssertNotEqual(edited, start)
        let reversed = Array(state.albumIDs.compactMap { state.albums[$0] }.reversed())
        state.apply(.albums(reversed))
        XCTAssertNotEqual(state.contentVersion, edited)
    }

    func testFavoriteSongsNewestFirst() throws {
        let state = makeState()
        let first = try XCTUnwrap(state.song("library-state-ZetaAlpha-1"))
        let second = try XCTUnwrap(state.song("library-state-ZetaAlpha-2"))
        state.apply(.favorite(first, true))
        state.apply(.favorite(second, true))
        XCTAssertEqual(state.favoriteSongs.map(\.id), [second.id, first.id])
        state.apply(.favorite(second, false))
        XCTAssertEqual(state.favoriteSongs.map(\.id), [first.id])
    }

    func testPlaylistsAndDownloadsAreReplacedWhole() throws {
        let state = makeState()
        let song = try XCTUnwrap(state.song("library-state-ZetaAlpha-1"))
        let a = UserPlaylist(id: UUID(), name: "A", items: [song], createdAt: Date(), updatedAt: Date())
        let b = UserPlaylist(id: UUID(), name: "B", items: [], createdAt: Date(), updatedAt: Date())
        state.apply(.playlists([a, b]))
        state.apply(.playlists([b]))
        XCTAssertEqual(state.playlistIDs, [b.id.uuidString])
        XCTAssertNil(state.playlistNames[a.id.uuidString])
        XCTAssertTrue(state.playlistSongs(a.id.uuidString).isEmpty)
        state.apply(.downloads([:]))
        XCTAssertTrue(state.downloads.isEmpty)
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

    func testMergeTrimsTheNewNamesAndKeepsTheArtistWhenItIsBlank() throws {
        let state = makeState()
        let alpha = try albumID(state, titled: "Zeta Alpha")
        let beta = try albumID(state, titled: "Zeta Beta")
        state.apply(.merge(albumIDs: [alpha, beta], title: "  Zeta Padded  ", artist: "   "))
        XCTAssertEqual(state.album(alpha)?.title, "Zeta Padded")
        XCTAssertEqual(state.album(alpha)?.artistName, "Probe Artist")
        state.apply(.merge(albumIDs: [alpha], title: "   ", artist: "Someone"))
        XCTAssertEqual(state.album(alpha)?.title, "Zeta Padded")
    }

    func testANewCoverFromTheTagEditorShowsAtOnce() throws {
        let state = makeState()
        let cover = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).jpg")
        try Data([0xFF, 0xD8, 0xFF]).write(to: cover)
        state.apply(.tags(["library-state-ZetaAlpha-1": DatabaseStore.TagOverride(customArtworkPath: cover.path)]))
        XCTAssertEqual(state.song("library-state-ZetaAlpha-1")?.artworkURL?.lastPathComponent, cover.lastPathComponent)
    }

    func testQueueKeepsStreamSongsOutsideTheLibrary() {
        let state = makeState()
        let stream = song("Zeta Elsewhere", "Stream Artist", 1)
        state.apply(.queue([stream, song("Zeta Alpha", "Probe Artist", 1)], position: 0))
        XCTAssertEqual(state.nowPlaying?.id, stream.id)
        XCTAssertEqual(state.queue.count, 2)
    }
}

private final class WriterCalls: @unchecked Sendable {
    private let lock = NSLock()
    private var tagStore: [(MediaItem, DatabaseStore.TagOverride?)] = []
    private var rememberStore: [[MediaItem]] = []
    private var unmergeStore: [String] = []
    private var removeStore: [(String, UUID)] = []
    private var artworkStore: [(URL, Bool, Bool)] = []

    var tags: [(MediaItem, DatabaseStore.TagOverride?)] { lock.lock(); defer { lock.unlock() }; return tagStore }
    var remembered: [[MediaItem]] { lock.lock(); defer { lock.unlock() }; return rememberStore }
    var unmerged: [String] { lock.lock(); defer { lock.unlock() }; return unmergeStore }
    var removed: [(String, UUID)] { lock.lock(); defer { lock.unlock() }; return removeStore }
    var artwork: [(URL, Bool, Bool)] { lock.lock(); defer { lock.unlock() }; return artworkStore }

    func recordTags(_ edits: [(MediaItem, DatabaseStore.TagOverride?)]) { lock.lock(); tagStore += edits; lock.unlock() }
    func recordRemember(_ items: [MediaItem]) { lock.lock(); rememberStore.append(items); lock.unlock() }
    func recordUnmerge(_ id: String) { lock.lock(); unmergeStore.append(id); lock.unlock() }
    func recordRemove(_ item: String, _ playlist: UUID) { lock.lock(); removeStore.append((item, playlist)); lock.unlock() }
    func recordArtwork(_ file: URL, _ hitsProbe: Bool, _ hitsOther: Bool) {
        lock.lock(); artworkStore.append((file, hitsProbe, hitsOther)); lock.unlock()
    }
}

@MainActor
final class LibraryStateChangeTests: XCTestCase {
    private let calls = WriterCalls()

    private func song(_ album: String, _ n: Int) -> MediaItem {
        let tag = album.replacingOccurrences(of: " ", with: "")
        let stream = URL(string: "https://example.com/change/\(tag)/\(n)")!
        return MediaItem(
            id: "library-change-\(tag)-\(n)",
            title: "\(album) Song \(n)",
            artistName: "Change Artist",
            albumTitle: album,
            albumArtistName: "Change Artist",
            duration: 200,
            artworkURL: nil,
            source: .catalogTrack(provider: "test", trackID: "change-\(tag)-\(n)", streamURL: stream),
            discNumber: 1,
            trackNumber: n
        )
    }

    private var libraryTracks: [MediaItem] { (1...3).map { song("Change Alpha", $0) } }

    private func makeState(withLibrary: Bool = true) -> LibraryState {
        let calls = calls
        let probe = song("Change Alpha", 1)
        let other = song("Change Other", 9)
        let writer = LibraryWriter(
            tags: { calls.recordTags($0) },
            merge: { _, _, _ in },
            favorite: { _, _ in },
            remember: { calls.recordRemember($0) },
            unmerge: { calls.recordUnmerge($0) },
            removePlaylistItem: { calls.recordRemove($0, $1) },
            playlistArtwork: { file, match in
                calls.recordArtwork(file, match(probe), match(other))
            },
            renamePlaylist: { _, _ in }, deletePlaylist: { _ in }, reorderPlaylist: { _, _ in },
            createPlaylist: { _, _ in }, addToPlaylist: { _, _ in }, moveBetweenPlaylists: { _, _, _ in },
            playlistHistory: { _ in false }, restoreRows: { _ in }, deleteRows: { _ in }, rescan: {})
        let state = LibraryState(writer: writer)
        if withLibrary { state.apply(.albums(MediaLibrary.group(intoAlbums: libraryTracks))) }
        return state
    }

    func testTagsWithNilOverrideReachTheWriterAsNil() {
        let state = makeState()
        let id = "library-change-ChangeAlpha-2"
        let cleared: [String: DatabaseStore.TagOverride?] = [id: nil]

        state.apply(.tags(cleared))

        XCTAssertEqual(calls.tags.count, 1)
        XCTAssertEqual(calls.tags.first?.0.id, id)
        XCTAssertNil(calls.tags.first?.1)
    }

    func testTagsForKeptOnlySongStillReachTheWriter() {
        let state = makeState()
        let streamed = song("Change Elsewhere", 1)
        state.apply(.queue([streamed], position: 0))
        XCTAssertNil(state.songs[streamed.id])
        let override = DatabaseStore.TagOverride(title: "Kept Rename")

        state.apply(.tags([streamed.id: override]))

        XCTAssertEqual(calls.tags.count, 1)
        XCTAssertEqual(calls.tags.first?.0.id, streamed.id)
        XCTAssertEqual(calls.tags.first?.1, override)
    }

    func testTagsForUnknownSongDoNotReachTheWriter() {
        let state = makeState()
        state.apply(.tags(["library-change-nobody": DatabaseStore.TagOverride(title: "X")]))
        XCTAssertTrue(calls.tags.isEmpty)
    }

    func testRememberCallsWriterOnceWithItems() {
        let state = makeState()
        let items = [song("Change Elsewhere", 1), song("Change Elsewhere", 2)]

        state.apply(.remember(items))

        XCTAssertEqual(calls.remembered.count, 1)
        XCTAssertEqual(calls.remembered.first?.map(\.id), items.map(\.id))
    }

    func testUnmergeCallsWriterOnceWithRecordID() {
        let state = makeState()
        state.apply(.unmerge(recordID: "record-42"))
        XCTAssertEqual(calls.unmerged, ["record-42"])
    }

    func testPlaylistItemRemovedCallsWriterOnceWithBothIDs() {
        let state = makeState()
        let playlist = UUID()

        state.apply(.playlistItemRemoved(itemID: "item-7", playlistID: playlist))

        XCTAssertEqual(calls.removed.count, 1)
        XCTAssertEqual(calls.removed.first?.0, "item-7")
        XCTAssertEqual(calls.removed.first?.1, playlist)
    }

    func testPlaylistArtworkPassesFileAndMatcherToWriter() {
        let state = makeState()
        let file = URL(fileURLWithPath: "/tmp/library-change-art.jpg")
        let probeID = song("Change Alpha", 1).id

        state.apply(.playlistArtwork(file: file, where: { $0.id == probeID }))

        XCTAssertEqual(calls.artwork.count, 1)
        XCTAssertEqual(calls.artwork.first?.0, file)
        XCTAssertEqual(calls.artwork.first?.1, true)
        XCTAssertEqual(calls.artwork.first?.2, false)
    }

    func testCountersBumpByExactlyOne() {
        let state = makeState()
        let before = (state.refreshes, state.downloadBatches, state.albumIndexes)

        state.apply(.refreshed)
        XCTAssertEqual(state.refreshes, before.0 + 1)
        XCTAssertEqual(state.downloadBatches, before.1)
        XCTAssertEqual(state.albumIndexes, before.2)

        state.apply(.downloadBatchFinished)
        XCTAssertEqual(state.refreshes, before.0 + 1)
        XCTAssertEqual(state.downloadBatches, before.1 + 1)
        XCTAssertEqual(state.albumIndexes, before.2)

        state.apply(.albumIndexChanged)
        XCTAssertEqual(state.refreshes, before.0 + 1)
        XCTAssertEqual(state.downloadBatches, before.1 + 1)
        XCTAssertEqual(state.albumIndexes, before.2 + 1)
    }

    func testWatchRefreshedRunsActionAfterApply() async {
        let state = makeState(withLibrary: false)
        let ran = expectation(description: "action ran")
        var count = 0
        state.watch(.refreshed) {
            count += 1
            ran.fulfill()
            return false
        }
        XCTAssertEqual(count, 0)

        state.apply(.refreshed)
        await fulfillment(of: [ran], timeout: 5)

        XCTAssertEqual(count, 1)
    }

    func testWatchReturningFalseStopsWatching() async {
        let state = makeState(withLibrary: false)
        var actionCount = 0
        let firstAction = expectation(description: "first action")
        state.watch(.refreshed) {
            actionCount += 1
            firstAction.fulfill()
            return false
        }
        var sentinelCount = 0
        let sentinelFirst = expectation(description: "sentinel first")
        let sentinelSecond = expectation(description: "sentinel second")
        state.watch(.refreshed) {
            sentinelCount += 1
            if sentinelCount == 1 { sentinelFirst.fulfill() } else { sentinelSecond.fulfill() }
            return true
        }

        state.apply(.refreshed)
        await fulfillment(of: [firstAction, sentinelFirst], timeout: 5)
        state.apply(.refreshed)
        await fulfillment(of: [sentinelSecond], timeout: 5)

        XCTAssertEqual(actionCount, 1)
        XCTAssertEqual(sentinelCount, 2)
    }

    func testWatchReturningTrueKeepsWatching() async {
        let state = makeState(withLibrary: false)
        var count = 0
        let first = expectation(description: "first")
        let second = expectation(description: "second")
        state.watch(.refreshed) {
            count += 1
            if count == 1 { first.fulfill() } else if count == 2 { second.fulfill() }
            return true
        }

        state.apply(.refreshed)
        await fulfillment(of: [first], timeout: 5)
        state.apply(.refreshed)
        await fulfillment(of: [second], timeout: 5)

        XCTAssertEqual(count, 2)
    }

    func testQueueResolvesEverySongEvenOutsideTheLibrary() {
        let state = makeState()
        let inLibrary = libraryTracks[0]
        let outside = [song("Change Elsewhere", 1), song("Change Elsewhere", 2)]
        let items = [outside[0], inLibrary, outside[1]]

        state.apply(.queue(items, position: 2))

        XCTAssertEqual(state.queue, items.map(\.id))
        XCTAssertEqual(state.queuePosition, 2)
        XCTAssertEqual(state.nowPlaying?.id, outside[1].id)
        for item in items {
            XCTAssertEqual(state.song(item.id)?.id, item.id)
        }
        XCTAssertNil(state.songs[outside[0].id])
    }

    func testTagEditOfASongOutsideTheLibraryShowsAndSurvivesAStaleMirror() {
        let log = WriteLog()
        let state = LibraryState(writer: LibraryWriter(tags: { log.record($0) }, merge: { _, _, _ in }, favorite: { _, _ in },
                                                       remember: { _ in }, unmerge: { _ in },
                                                       removePlaylistItem: { _, _ in }, playlistArtwork: { _, _ in },
                                                       renamePlaylist: { _, _ in }, deletePlaylist: { _ in }, reorderPlaylist: { _, _ in },
                                                       createPlaylist: { _, _ in }, addToPlaylist: { _, _ in }, moveBetweenPlaylists: { _, _, _ in },
                                                       playlistHistory: { _ in false }, restoreRows: { _ in }, deleteRows: { _ in }, rescan: {},
                                                       override: { item in log.edits.last { $0.0.id == item.id }?.1 ?? nil }))
        state.apply(.albums(MediaLibrary.group(intoAlbums: libraryTracks)))
        let outside = song("Queue Only", 1)
        state.apply(.queue([outside], position: 0))
        state.apply(.tags([outside.id: DatabaseStore.TagOverride(title: "Fixed Title")]))
        XCTAssertEqual(state.song(outside.id)?.title, "Fixed Title")
        state.apply(.queue([outside], position: 0))
        XCTAssertEqual(state.song(outside.id)?.title, "Fixed Title")
    }

    func testFavoriteSavedUnderAnOldPathIsListedOnceAsTheLibrarySong() {
        let state = makeState()
        let base = "/var/mobile/Containers/Data/Application/"
        let newURL = URL(fileURLWithPath: base + "NEW/Documents/Music/Fav/1.m4a")
        let library = MediaItem(id: "local." + newURL.path, title: "Fav Song", artistName: "Fav Artist",
                                albumTitle: "Fav Album", albumArtistName: "Fav Artist", duration: 100, artworkURL: nil,
                                source: .localFile(fileURL: newURL))
        var saved = library
        saved.id = "local." + base + "OLD/Documents/Music/Fav/1.m4a"
        saved.source = .localFile(fileURL: URL(fileURLWithPath: base + "OLD/Documents/Music/Fav/1.m4a"))
        state.apply(.albums(MediaLibrary.group(intoAlbums: libraryTracks + [library])))
        let gone = song("Gone Album", 1)
        state.apply(.favorites([FavoritesStore.stableKey(saved.id), FavoritesStore.stableKey(gone.id)], kept: [saved]))
        XCTAssertEqual(state.favoriteSongs.map(\.id), [library.id])
    }
}
