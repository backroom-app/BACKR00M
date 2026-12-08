import XCTest
@testable import Backroom

final class ArtworkKeepTests: XCTestCase {
    private func cover(_ name: String) -> URL {
        ArtworkStore.artworkFolder.appendingPathComponent(name)
    }

    private func names(_ urls: [URL]) -> Set<String> { Set(urls.map(\.lastPathComponent)) }

    private let embedded = "Night - Disc 1 - aaa.jpg"
    private let picked = "Night - Disc 1 - bbb.jpg"
    private let savedAlbum = "Night - Disc 1 - ccc.jpg"
    private let deletedSong = "Gone - Disc 1 - ddd.jpg"
    private let stray = "Old - Disc 1 - eee.jpg"

    private var files: [URL] { [embedded, picked, savedAlbum, deletedSong, stray].map(cover) }

    private var holders: ArtworkStore.CoverHolders {
        var holders = ArtworkStore.CoverHolders()
        holders.rows = [cover(embedded)]
        holders.userFiles = [cover(picked), cover(savedAlbum), cover(deletedSong)]
        return holders
    }

    func testCleanupKeepsPickedSavedAndDeletedSongCovers() {
        let gone = ArtworkStore.removable(files, holders: holders, regenerating: false)
        XCTAssertEqual(names(gone), [stray])
    }

    func testRegenerateKeepsOnlyWhatTheUserMadeOrChose() {
        var holders = holders
        holders.assigned = ["aaa"]
        let gone = ArtworkStore.removable(files, holders: holders, regenerating: true)
        XCTAssertEqual(names(gone), [stray])
    }

    func testRegenerateRemovesCoversThatCanBeReadAgain() {
        let gone = ArtworkStore.removable(files, holders: holders, regenerating: true)
        XCTAssertEqual(names(gone), [embedded, stray])
    }

    func testCleanupMatchesCoversSavedUnderAnOldAppFolder() {
        var holders = ArtworkStore.CoverHolders()
        holders.userFiles = [URL(fileURLWithPath: "/var/mobile/Containers/Data/Application/OLD/Documents/Artwork/\(picked)")]
        let gone = ArtworkStore.removable([cover(picked)], holders: holders, regenerating: false)
        XCTAssertTrue(gone.isEmpty)
    }

    func testUseAutomaticPicksTheCoverTheSongsCameWith() {
        let rows = (0..<3).map { _ in ArtworkStore.CoverRow(current: "picked", original: "embedded") }
        XCTAssertEqual(ArtworkStore.automaticContent(rows, bytes: { _ in 1 }), "embedded")
    }

    func testUseAutomaticFallsBackToTheCurrentCoverWhenTheOriginalIsUnknown() {
        let rows = [ArtworkStore.CoverRow(current: "a", original: nil),
                    ArtworkStore.CoverRow(current: "a", original: nil),
                    ArtworkStore.CoverRow(current: "b", original: nil)]
        XCTAssertEqual(ArtworkStore.automaticContent(rows, bytes: { _ in 1 }), "a")
    }
}
