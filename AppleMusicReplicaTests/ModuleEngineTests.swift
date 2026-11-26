import XCTest
@testable import Backroom

@MainActor
final class ModuleEngineTests: XCTestCase {
    private func install(_ id: String, searchBody: String) throws {
        let script = "return { id: '\(id)', name: '\(id)', searchTracks: function (q, limit, ctx) { \(searchBody) } };"
        _ = try ModuleEngine.shared.install(script: script, sourceURL: URL(string: "https://example.invalid/\(id).js")!)
    }

    func testReplyThatResolvesTwiceSettlesOnce() async throws {
        let id = "test-twice-\(UUID().uuidString)"
        try install(id, searchBody: """
        return { then: function (ok, bad) { ok({ tracks: [{ id: 'a', title: 'A', artist: 'X' }] }); ok({ tracks: [] }); } };
        """)
        defer { ModuleEngine.shared.remove(moduleID: id) }
        let tracks = try await ModuleEngine.shared.searchTracks(moduleID: id, query: "q")
        XCTAssertEqual(tracks.map(\.id), ["a"])
    }

    func testCancelEndsAModuleCallThatNeverAnswers() async throws {
        let id = "test-hang-\(UUID().uuidString)"
        try install(id, searchBody: "return new Promise(function () {});")
        defer { ModuleEngine.shared.remove(moduleID: id) }
        let ended = expectation(description: "module call ended after cancel")
        let task = Task {
            _ = try? await ModuleEngine.shared.searchTracks(moduleID: id, query: "q")
            ended.fulfill()
        }
        await Task.yield()
        task.cancel()
        await fulfillment(of: [ended], timeout: 2)
    }
    func testFetchThatCannotConnectRejects() async throws {
        let id = "test-offline-\(UUID().uuidString)"
        try install(id, searchBody: """
        return fetch('http://127.0.0.1:1/none').then(
          function (r) { return { tracks: [{ id: 'status' + r.status, title: 'x', artist: 'y' }] }; },
          function (e) { return { tracks: [{ id: 'rejected', title: 'x', artist: 'y' }] }; });
        """)
        defer { ModuleEngine.shared.remove(moduleID: id) }
        let tracks = try await ModuleEngine.shared.searchTracks(moduleID: id, query: "q")
        XCTAssertEqual(tracks.map(\.id), ["rejected"])
    }
}
