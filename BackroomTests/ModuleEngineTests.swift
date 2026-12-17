import XCTest
@testable import Backroom

@MainActor
final class ModuleEngineTests: XCTestCase {
    private func install(_ id: String, searchBody: String) throws {
        let script = "return { id: '\(id)', hosts: ['example.invalid'], name: '\(id)', searchTracks: function (q, limit, ctx) { \(searchBody) } };"
        _ = try ModuleEngine.shared.install(script: script, sourceURL: URL(string: "https://example.invalid/\(id).js")!)
    }

    func testMissingModuleDetailsStayEmpty() throws {
        let id = "test-bare-\(UUID().uuidString)"
        let info = try ModuleEngine.shared.install(script: "return { id: '\(id)', hosts: ['example.invalid'], searchTracks: function () { return { tracks: [] }; } };",
                                                   sourceURL: URL(string: "https://example.invalid/\(id).js")!)
        defer { ModuleEngine.shared.remove(moduleID: id) }
        XCTAssertNil(info.author)
        XCTAssertNil(info.description)
        XCTAssertEqual(info.version, "0")
        XCTAssertEqual(info.name, id)
    }

    func testModuleWithoutIDIsRefused() {
        defer { ModuleEngine.shared.remove(moduleID: "undefined") }
        XCTAssertThrowsError(try ModuleEngine.shared.install(script: "return { searchTracks: function () { return { tracks: [] }; } };",
                                                             sourceURL: URL(string: "https://example.invalid/no-id.js")!))
    }

    func testStreamLinkMustBeAWebAddress() async throws {
        let id = "test-file-link-\(UUID().uuidString)"
        _ = try ModuleEngine.shared.install(
            script: "return { id: '\(id)', hosts: ['example.invalid'], searchTracks: function () { return { tracks: [] }; }, getTrackStreamUrl: function () { return { streamUrl: 'file:///private/var/mobile/x.m4a' }; } };",
            sourceURL: URL(string: "https://example.invalid/\(id).js")!)
        defer { ModuleEngine.shared.remove(moduleID: id) }
        let result = try? await ModuleEngine.shared.streamURL(moduleID: id, trackID: "1")
        XCTAssertNil(result)
    }

    func testOneBadSongDoesNotDropTheList() async throws {
        let id = "test-bad-row-\(UUID().uuidString)"
        try install(id, searchBody: "return { tracks: [null, 'x', { id: 'a', title: 'A', artist: 'X' }] };")
        defer { ModuleEngine.shared.remove(moduleID: id) }
        let tracks = try await ModuleEngine.shared.searchTracks(moduleID: id, query: "q")
        XCTAssertEqual(tracks.map(\.id), ["a"])
    }

    func testBrokenScriptSaysWhatBroke() {
        XCTAssertThrowsError(try ModuleEngine.shared.install(script: "return { id: 'broken', searchTracks: function ( { } };",
                                                             sourceURL: URL(string: "https://example.invalid/broken.js")!)) { error in
            XCTAssertEqual(error.localizedDescription, "Its script has an error, so it can't be loaded.")
            XCTAssertTrue((error as? ModuleError)?.detail?.contains("SyntaxError") == true, "\(error)")
        }
    }

    func testModuleIDThatIsAPathIsRefused() {
        defer { ModuleEngine.shared.remove(moduleID: "../outside") }
        XCTAssertThrowsError(try ModuleEngine.shared.install(script: "return { id: '../outside', searchTracks: function () { return { tracks: [] }; } };",
                                                             sourceURL: URL(string: "https://example.invalid/outside.js")!))
    }

    func testModuleFetchesKeepTheirOwnCookies() {
        let storage = ModuleEngine.moduleFetchConfiguration.httpCookieStorage
        XCTAssertNotNil(storage)
        XCTAssertFalse(storage === HTTPCookieStorage.shared)
    }

    func testSavedEmptyTextReadsBackEmpty() async throws {
        let id = "test-empty-\(UUID().uuidString)"
        try install(id, searchBody: """
        return AsyncStorage.setItem('k', '')
          .then(function () { return Promise.all([AsyncStorage.getItem('k'), AsyncStorage.getItem('never')]); })
          .then(function (v) {
            return { tracks: v.map(function (x, i) { return { id: (x === null ? 'missing' : 'text:' + x) + i, title: 'x', artist: 'y' }; }) };
          });
        """)
        defer { ModuleEngine.shared.remove(moduleID: id) }
        let tracks = try await ModuleEngine.shared.searchTracks(moduleID: id, query: "q")
        XCTAssertEqual(tracks.map(\.id), ["text:0", "missing1"])
    }

    func testPreparedModuleDoesNotReplaceTheRunningOne() async throws {
        let id = "test-prepare-\(UUID().uuidString)"
        try install(id, searchBody: "return { tracks: [{ id: 'running', title: 'x', artist: 'y' }] };")
        defer { ModuleEngine.shared.remove(moduleID: id) }
        let other = "return { id: '\(id)', hosts: ['example.invalid'], searchTracks: function () { return { tracks: [{ id: 'other', title: 'x', artist: 'y' }] }; } };"
        _ = try ModuleEngine.shared.prepare(script: other, sourceURL: URL(string: "https://example.invalid/other.js")!)
        let tracks = try await ModuleEngine.shared.searchTracks(moduleID: id, query: "q")
        XCTAssertEqual(tracks.map(\.id), ["running"])
    }

    func testModuleSeesItsStorageWhileLoading() async throws {
        let id = "test-storage-load-\(UUID().uuidString)"
        let script = "var seen = typeof AsyncStorage; return { id: '\(id)', hosts: ['example.invalid'], searchTracks: function () { return { tracks: [{ id: seen, title: 'x', artist: 'y' }] }; } };"
        _ = try ModuleEngine.shared.install(script: script, sourceURL: URL(string: "https://example.invalid/\(id).js")!)
        defer { ModuleEngine.shared.remove(moduleID: id) }
        let tracks = try await ModuleEngine.shared.searchTracks(moduleID: id, query: "q")
        XCTAssertEqual(tracks.map(\.id), ["object"])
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
    func testOneModuleCannotCancelAnotherModulesTimer() async throws {
        let a = "test-timer-a-\(UUID().uuidString)"
        let b = "test-timer-b-\(UUID().uuidString)"
        try install(a, searchBody: """
        return new Promise(function (ok) { setTimeout(function () { ok({ tracks: [{ id: 'a', title: 'x', artist: 'y' }] }); }, 100); });
        """)
        try install(b, searchBody: """
        for (var i = 0; i < 100000; i++) { clearTimeout(i); }
        return { tracks: [] };
        """)
        defer {
            ModuleEngine.shared.remove(moduleID: a)
            ModuleEngine.shared.remove(moduleID: b)
        }
        let answered = expectation(description: "module A's timer fired")
        let task = Task {
            let tracks = try? await ModuleEngine.shared.searchTracks(moduleID: a, query: "q")
            if tracks?.map(\.id) == ["a"] { answered.fulfill() }
        }
        await Task.yield()
        _ = try await ModuleEngine.shared.searchTracks(moduleID: b, query: "q")
        await fulfillment(of: [answered], timeout: 2)
        task.cancel()
    }
}

private extension ModuleEngine {
    @discardableResult
    func install(script: String, sourceURL: URL) throws -> ModuleInfo {
        activate(try prepare(script: script, sourceURL: sourceURL))
    }
}
