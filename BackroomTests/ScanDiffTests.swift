import AVFoundation
import XCTest
@testable import Backroom

/// The incremental scanner's diff rules — pure once `planScan` is fed the
/// folder's URLs + modification times. These are the behaviors the review
/// wanted locked: untouched files are skipped, mtime changes or parser
/// version bumps re-parse, and vanished files drop their rows.
final class ScanDiffTests: XCTestCase {
    private func entry(_ path: String,
                       modified: TimeInterval,
                       version: Int? = DatabaseStore.databaseVersion,
                       title: String = "Track",
                       album: String? = "Album") -> DatabaseStore.StoredEntry {
        let url = URL(fileURLWithPath: path)
        let item = MediaItem(
            id: "local.\(path)",
            title: title,
            artistName: "Artist",
            albumTitle: album,
            albumArtistName: nil,
            duration: 180,
            artworkURL: nil,
            source: .localFile(fileURL: url)
        )
        return DatabaseStore.StoredEntry(modified: modified, item: item, version: version)
    }

    func testUntouchedFilesAreSkipped() {
        let url = URL(fileURLWithPath: "/music/a.mp3")
        let plan = LibraryScanner.planScan(
            urls: [url],
            modifiedTimes: ["/music/a.mp3": 100],
            oldEntries: ["/music/a.mp3": entry("/music/a.mp3", modified: 100)]
        )
        XCTAssertTrue(plan.toParse.isEmpty)
        XCTAssertTrue(plan.removedPaths.isEmpty)
    }

    func testNewFileIsParsed() {
        let url = URL(fileURLWithPath: "/music/new.m4a")
        let plan = LibraryScanner.planScan(
            urls: [url],
            modifiedTimes: ["/music/new.m4a": 5],
            oldEntries: [:]
        )
        XCTAssertEqual(plan.toParse, [url])
    }

    func testModifiedFileIsReparsed() {
        let url = URL(fileURLWithPath: "/music/a.mp3")
        let plan = LibraryScanner.planScan(
            urls: [url],
            modifiedTimes: ["/music/a.mp3": 200], // file touched since row wrote
            oldEntries: ["/music/a.mp3": entry("/music/a.mp3", modified: 100)]
        )
        XCTAssertEqual(plan.toParse, [url])
    }

    func testParserVersionBumpReparsesEvenIfMtimeUnchanged() {
        let url = URL(fileURLWithPath: "/music/a.mp3")
        let stale = entry("/music/a.mp3", modified: 100, version: nil) // old parser
        let plan = LibraryScanner.planScan(
            urls: [url],
            modifiedTimes: ["/music/a.mp3": 100], // identical mtime
            oldEntries: ["/music/a.mp3": stale]
        )
        XCTAssertEqual(plan.toParse, [url], "Older-parser rows must re-parse")
    }

    func testVanishedFileDropsItsRow() {
        let gone = URL(fileURLWithPath: "/music/gone.flac")
        let plan = LibraryScanner.planScan(
            urls: [],
            modifiedTimes: [:],
            oldEntries: ["/music/gone.flac": entry("/music/gone.flac", modified: 100)]
        )
        XCTAssertEqual(plan.removedPaths, ["/music/gone.flac"])
        XCTAssertTrue(plan.toParse.isEmpty)
    }

    func testMixedScan() {
        let keep = URL(fileURLWithPath: "/music/keep.mp3")
        let edited = URL(fileURLWithPath: "/music/edited.m4a")
        let fresh = URL(fileURLWithPath: "/music/fresh.flac")
        let plan = LibraryScanner.planScan(
            urls: [keep, edited, fresh],
            modifiedTimes: [
                "/music/keep.mp3": 10,
                "/music/edited.m4a": 55,
                "/music/fresh.flac": 1,
            ],
            oldEntries: [
                "/music/keep.mp3": entry("/music/keep.mp3", modified: 10),      // untouched
                "/music/edited.m4a": entry("/music/edited.m4a", modified: 40),  // changed
                "/music/gone.flac": entry("/music/gone.flac", modified: 99),    // vanished
            ]
        )
        XCTAssertEqual(plan.toParse.map(\.path), ["/music/edited.m4a", "/music/fresh.flac"])
        XCTAssertEqual(plan.removedPaths, ["/music/gone.flac"])
    }

    private func makeLibraryFolder(_ name: String) throws -> URL {
        let folder = DatabaseStore.folder.appendingPathComponent(name, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        addTeardownBlock { try? FileManager.default.removeItem(at: folder) }
        return folder
    }

    func testArchivingLastSongLeavesEmptyFolderInPlace() throws {
        let fm = FileManager.default
        let folder = try makeLibraryFolder("ArchiveTest-\(UUID().uuidString)")
        let song = folder.appendingPathComponent("only.mp3")
        fm.createFile(atPath: song.path, contents: Data([0]))
        let result = try LibraryScanner.archiveFile(at: song)
        defer {
            try? fm.removeItem(at: result.archivedURL)
            try? fm.removeItem(at: folder)
        }
        XCTAssertTrue(fm.fileExists(atPath: folder.path))
        XCTAssertEqual(result.emptiedFolder?.url.standardizedFileURL, folder.standardizedFileURL)
    }

    func testEmptiedFolderIsRemovedWhenConfirmed() throws {
        let fm = FileManager.default
        let folder = try makeLibraryFolder("ArchiveTest-\(UUID().uuidString)")
        let song = folder.appendingPathComponent("only.mp3")
        fm.createFile(atPath: song.path, contents: Data([0]))
        let result = try LibraryScanner.archiveFile(at: song)
        defer { try? fm.removeItem(at: result.archivedURL) }
        let emptied = try XCTUnwrap(result.emptiedFolder)
        XCTAssertTrue(fm.fileExists(atPath: folder.path))
        XCTAssertTrue(LibraryScanner.removeEmptiedFolder(emptied))
        XCTAssertFalse(fm.fileExists(atPath: folder.path))
    }

    func testRemoveEmptiedFolderKeepsFolderThatHasFilesAgain() throws {
        let fm = FileManager.default
        let folder = try makeLibraryFolder("ArchiveTest-\(UUID().uuidString)")
        let song = folder.appendingPathComponent("only.mp3")
        fm.createFile(atPath: song.path, contents: Data([0]))
        let result = try LibraryScanner.archiveFile(at: song)
        defer {
            try? fm.removeItem(at: result.archivedURL)
            try? fm.removeItem(at: folder)
        }
        let emptied = try XCTUnwrap(result.emptiedFolder)
        fm.createFile(atPath: song.path, contents: Data([0]))
        XCTAssertFalse(LibraryScanner.removeEmptiedFolder(emptied))
        XCTAssertTrue(fm.fileExists(atPath: folder.path))
    }

    func testArchivingSongKeepsFolderWithOtherFiles() throws {
        let fm = FileManager.default
        let folder = try makeLibraryFolder("ArchiveTest-\(UUID().uuidString)")
        let song = folder.appendingPathComponent("only.mp3")
        let sidecar = folder.appendingPathComponent("only.lrc")
        fm.createFile(atPath: song.path, contents: Data([0]))
        fm.createFile(atPath: sidecar.path, contents: Data([0]))
        let result = try LibraryScanner.archiveFile(at: song)
        defer {
            try? fm.removeItem(at: result.archivedURL)
            try? fm.removeItem(at: folder)
        }
        XCTAssertTrue(fm.fileExists(atPath: folder.path))
        XCTAssertNil(result.emptiedFolder)
    }

    func testRootArchiveAndFavoritesAreNeverOffered() throws {
        let fm = FileManager.default
        let favorite = DatabaseStore.favoritesFolder.appendingPathComponent("fav-\(UUID().uuidString).mp3")
        try fm.createDirectory(at: DatabaseStore.favoritesFolder, withIntermediateDirectories: true)
        fm.createFile(atPath: favorite.path, contents: Data([0]))
        addTeardownBlock { try? FileManager.default.removeItem(at: favorite) }
        let archivedFavorite = try LibraryScanner.archiveFile(at: favorite)
        let favoriteCopy = archivedFavorite.archivedURL
        addTeardownBlock { try? FileManager.default.removeItem(at: favoriteCopy) }
        let loose = DatabaseStore.folder.appendingPathComponent("loose-\(UUID().uuidString).mp3")
        fm.createFile(atPath: loose.path, contents: Data([0]))
        addTeardownBlock { try? FileManager.default.removeItem(at: loose) }
        let archivedLoose = try LibraryScanner.archiveFile(at: loose)
        let looseCopy = archivedLoose.archivedURL
        addTeardownBlock { try? FileManager.default.removeItem(at: looseCopy) }
        XCTAssertNil(archivedFavorite.emptiedFolder)
        XCTAssertNil(archivedLoose.emptiedFolder)
        XCTAssertFalse(LibraryScanner.canOfferRemoval(of: DatabaseStore.folder))
        XCTAssertFalse(LibraryScanner.canOfferRemoval(of: LibraryScanner.archiveFolder))
        XCTAssertFalse(LibraryScanner.canOfferRemoval(of: DatabaseStore.favoritesFolder))
        XCTAssertFalse(LibraryScanner.canOfferRemoval(
            of: LibraryScanner.archiveFolder.appendingPathComponent("Nested", isDirectory: true)))
        XCTAssertFalse(LibraryScanner.removeEmptiedFolder(
            .init(url: DatabaseStore.favoritesFolder, contents: [])))
        XCTAssertTrue(fm.fileExists(atPath: DatabaseStore.favoritesFolder.path))
        XCTAssertTrue(fm.fileExists(atPath: DatabaseStore.folder.path))
        XCTAssertTrue(fm.fileExists(atPath: LibraryScanner.archiveFolder.path))
    }

    func testEmptiedFolderNamesAlbumsOrSongsInsideThatFolderOnly() {
        let entries: [String: DatabaseStore.StoredEntry] = [
            "/music/Pink Tape/1.mp3": entry("/music/Pink Tape/1.mp3", modified: 1, album: "Pink Tape"),
            "/music/Pink Tape/2.mp3": entry("/music/Pink Tape/2.mp3", modified: 1, album: "Pink Tape"),
            "/music/Pink Tape/3.mp3": entry("/music/Pink Tape/3.mp3", modified: 1, album: "Other"),
            "/music/Pink Tape Two/4.mp3": entry("/music/Pink Tape Two/4.mp3", modified: 1, album: "Ghost"),
            "/music/Loose/5.mp3": entry("/music/Loose/5.mp3", modified: 1, title: "Song A", album: nil),
        ]
        XCTAssertEqual(
            LibraryScanner.contentNames(of: URL(fileURLWithPath: "/music/Pink Tape"), in: entries),
            ["Other", "Pink Tape"])
        XCTAssertEqual(
            LibraryScanner.contentNames(of: URL(fileURLWithPath: "/music/Loose"), in: entries),
            ["Song A"])
    }

    func testEmptiedFolderMessageListsFirstFiveThenCount() {
        let folder = LibraryScanner.EmptiedFolder(
            url: URL(fileURLWithPath: "/music/Pink Tape"),
            contents: ["A", "B", "C", "D", "E", "F", "G"])
        XCTAssertEqual(folder.name, "Pink Tape")
        XCTAssertEqual(folder.contentsSummary, "A, B, C, D, E and 2 more")
        XCTAssertEqual(folder.message, "Before you deleted these, this folder contained: A, B, C, D, E and 2 more. Would you like to delete the now empty folder?")
        let short = LibraryScanner.EmptiedFolder(url: folder.url, contents: ["A", "B"])
        XCTAssertEqual(short.contentsSummary, "A, B")
        let none = LibraryScanner.EmptiedFolder(url: folder.url, contents: [])
        XCTAssertEqual(none.message, "Would you like to delete the now empty folder?")
    }

    func testStreamedRowKeyedByPathLikeIDIsNeverRemoved() {
        let item = MediaItem(
            id: "/stream/track",
            title: "Streamed",
            artistName: "Artist",
            albumTitle: "Album",
            albumArtistName: nil,
            duration: 180,
            artworkURL: nil,
            source: .catalogTrack(provider: "p", trackID: "1", streamURL: URL(string: "https://example.com/a.mp3")!)
        )
        let stored = DatabaseStore.StoredEntry(modified: 0, item: item, version: DatabaseStore.databaseVersion)
        let plan = LibraryScanner.planScan(urls: [], modifiedTimes: [:], oldEntries: ["/stream/track": stored])
        XCTAssertTrue(plan.removedPaths.isEmpty)
    }
}

final class LibraryContainerTests: XCTestCase {
    private func item(_ path: String, id: String? = nil, title: String = "Song") -> MediaItem {
        MediaItem(id: id ?? "local.\(path)", title: title, artistName: "A", albumTitle: "Al",
                  albumArtistName: nil, duration: 1, artworkURL: nil,
                  source: .localFile(fileURL: URL(fileURLWithPath: path)))
    }

    func testRowFromOldContainerPointsAtCurrentDocuments() {
        let old = item("/var/mobile/Containers/Data/Application/OLD-UUID/Documents/Artist/Album/a.mp3")
        let moved = DatabaseStore.rebasedToDocuments(old, documents: "/var/mobile/Containers/Data/Application/NEW-UUID/Documents")
        XCTAssertEqual(moved.localFileURL?.path, "/private/var/mobile/Containers/Data/Application/NEW-UUID/Documents/Artist/Album/a.mp3")
        XCTAssertEqual(moved.id, "local.\(moved.localFileURL!.path)")
    }

    func testPlaylistFromOldContainerLoadsAsCurrentDocuments() {
        let old = item("/var/mobile/Containers/Data/Application/OLD-UUID/Documents/x.flac")
        let playlist = UserPlaylist(id: UUID(), name: "P", items: [old], createdAt: Date(), updatedAt: Date())
        let loaded = PlaylistStore.restoredPlaylists([playlist])
        XCTAssertEqual(loaded.first?.items.first?.localFileURL?.path,
                       DatabaseStore.canonicalLocalPath(DatabaseStore.folder.appendingPathComponent("x.flac").path))
    }

    func testHistoryFromOldContainerLoadsAsCurrentDocuments() {
        let old = item("/var/mobile/Containers/Data/Application/OLD-UUID/Documents/x.flac")
        let entry = PlayHistoryEntry(id: UUID(), item: old, playedAt: Date())
        let loaded = PlayHistoryStore.restoredEntries([entry])
        XCTAssertEqual(loaded.first?.item.localFileURL?.path,
                       DatabaseStore.canonicalLocalPath(DatabaseStore.folder.appendingPathComponent("x.flac").path))
    }

    func testSessionFromOldContainerLoadsAsCurrentDocuments() {
        let old = item("/var/mobile/Containers/Data/Application/OLD-UUID/Documents/x.flac")
        let session = SavedPlaybackSession(track: old, queue: [old], queuePosition: 0,
                                           elapsed: 0, queueDuration: nil)
        let restored = session.rebasedToCurrentContainer()
        let expected = DatabaseStore.canonicalLocalPath(DatabaseStore.folder.appendingPathComponent("x.flac").path)
        XCTAssertEqual(restored.track.localFileURL?.path, expected)
        XCTAssertEqual(restored.queue.first?.localFileURL?.path, expected)
    }

    @MainActor func testMissingFileFallsBackToLibrarySongWithSameFilename() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let real = dir.appendingPathComponent("x.flac")
        FileManager.default.createFile(atPath: real.path, contents: Data())
        let missing = item("/var/mobile/Containers/Data/Application/OLD-UUID/Documents/x.flac")
        let twin = item(real.path)
        XCTAssertEqual(PlaybackCoordinator.libraryTwin(for: missing, in: [twin])?.localFileURL?.path, real.path)
    }

    func testRowInCurrentContainerIsUntouched() {
        let path = "/private/var/mobile/Containers/Data/Application/NEW-UUID/Documents/a.mp3"
        let row = item(path)
        XCTAssertEqual(DatabaseStore.rebasedToDocuments(row, documents: "/var/mobile/Containers/Data/Application/NEW-UUID/Documents"), row)
    }

    func testScanProgressReplacesRowsAlreadyShown() {
        let path = "/docs/a.mp3"
        let shown = [item(path, title: "Old")]
        let merged = LibraryScanner.mergingProgress(shown, with: [item(path, title: "New")])
        XCTAssertEqual(merged.count, 1)
        XCTAssertEqual(merged.first?.title, "New")
    }

    func testScanProgressKeepsOtherRowsAndAddsNewOnes() {
        let merged = LibraryScanner.mergingProgress([item("/docs/a.mp3")], with: [item("/docs/b.mp3")])
        XCTAssertEqual(merged.count, 2)
    }

    func testScanCommitKeepsChangesMadeWhileTheScanRan() {
        func entry(_ path: String, modified: TimeInterval) -> DatabaseStore.StoredEntry {
            DatabaseStore.StoredEntry(modified: modified, item: item(path), version: DatabaseStore.databaseVersion)
        }
        let fresh = [
            "/music/kept.mp3": entry("/music/kept.mp3", modified: 1),
            "/music/back.mp3": entry("/music/back.mp3", modified: 5),
        ]
        let upserted = [
            "/music/deleted.mp3": entry("/music/deleted.mp3", modified: 1),
            "/music/kept.mp3": entry("/music/kept.mp3", modified: 2),
        ]
        let onDisk: Set<String> = ["/music/kept.mp3", "/music/back.mp3"]
        let out = DatabaseStore.applyingScan(removed: ["/music/back.mp3", "/music/gone.mp3"], upserted: upserted,
                                             to: fresh, fileExists: { onDisk.contains($0) })
        XCTAssertNil(out["/music/deleted.mp3"])
        XCTAssertEqual(out["/music/kept.mp3"]?.modified, 2)
        XCTAssertEqual(out["/music/back.mp3"]?.modified, 5)
        XCTAssertNil(out["/music/gone.mp3"])
    }

    func testArchiveAndFavoritesFoldersAreSkippedWhateverTheFolderSpelling() {
        let root = "/var/mobile/Containers/Data/Application/APP/Documents/Music"
        for base in [root, "/private" + root] {
            XCTAssertTrue(LibraryScanner.isReserved(base + "/Favorites/a.m4a", under: root), base)
            XCTAssertTrue(LibraryScanner.isReserved(base + "/Archive/b.m4a", under: root), base)
            XCTAssertFalse(LibraryScanner.isReserved(base + "/Artist/Favorites/c.m4a", under: root), base)
            XCTAssertFalse(LibraryScanner.isReserved(base + "/Favorites Mix/d.m4a", under: root), base)
        }
    }

    private func song(_ title: String, album: String?, artist: String) -> MediaItem {
        MediaItem(id: "local./music/01 file.m4a", title: title, artistName: artist, albumTitle: album,
                  albumArtistName: nil, duration: 180, artworkURL: nil,
                  source: .localFile(fileURL: URL(fileURLWithPath: "/music/01 file.m4a")))
    }

    func testReReadSongKeepsItsExplicitMarkIsrcAndDateAdded() {
        var old = song("Song", album: "Album", artist: "Artist")
        old.isExplicit = true
        old.isrc = "USX9P0000001"
        old.dateAdded = Date(timeIntervalSince1970: 1_000)
        var fresh = song("Song", album: "Album", artist: "Artist")
        fresh.dateAdded = Date(timeIntervalSince1970: 9_000)
        let merged = LibraryScanner.mergingReparse(fresh, over: old, fallbackTitle: "01 file").item
        XCTAssertTrue(merged.isExplicit)
        XCTAssertEqual(merged.isrc, "USX9P0000001")
        XCTAssertEqual(merged.dateAdded, Date(timeIntervalSince1970: 1_000))
    }

    func testNewTagsOfASongWithNoAlbumTagWinOverTheSavedOnes() {
        var old = song("Old Title", album: nil, artist: "Old Artist")
        old.genre = "Rock"
        old.year = 1990
        var fresh = song("New Title", album: nil, artist: "New Artist")
        fresh.genre = "Pop"
        fresh.year = 2001
        let merged = LibraryScanner.mergingReparse(fresh, over: old, fallbackTitle: "01 file").item
        XCTAssertEqual(merged.title, "New Title")
        XCTAssertEqual(merged.artistName, "New Artist")
        XCTAssertEqual(merged.genre, "Pop")
        XCTAssertEqual(merged.year, 2001)
        let untitled = song("01 file", album: nil, artist: "")
        let keptTitle = LibraryScanner.mergingReparse(untitled, over: old, fallbackTitle: "01 file").item
        XCTAssertEqual(keptTitle.title, "Old Title")
        XCTAssertEqual(keptTitle.artistName, "Old Artist")
    }

    func testItunesGenreTagIsRead() {
        for id in [AVMetadataIdentifier.iTunesMetadataUserGenre, .id3MetadataContentType] {
            XCTAssertTrue(LibraryScanner.isGenreIdentifier(id.rawValue.lowercased()), id.rawValue)
        }
        XCTAssertFalse(LibraryScanner.isGenreIdentifier(AVMetadataIdentifier.iTunesMetadataSongName.rawValue.lowercased()))
    }
}
