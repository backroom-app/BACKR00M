import XCTest
@testable import Backroom

@MainActor
final class ScrobbleServiceTests: XCTestCase {
    func testSignedOutFlushDropsEveryWaitingPlay() async throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let url = folder.appendingPathComponent("Scrobble Queue.json")
        let waiting = [ScrobbleItem(artist: "Queen", track: "Bohemian Rhapsody", album: nil, albumArtist: nil,
                                    timestamp: Date(timeIntervalSince1970: 1_700_000_000), duration: 354)]
        try JSONEncoder().encode(waiting).write(to: url)
        let service = ScrobbleService(cacheURL: url, isSignedIn: { false })
        XCTAssertEqual(service.pendingCount, 1)
        await service.flushCache()
        XCTAssertEqual(service.pendingCount, 0)
    }
}
