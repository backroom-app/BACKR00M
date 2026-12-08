import XCTest
@testable import Backroom

final class AppDataRegistryTests: XCTestCase {
    private var root: URL!

    override func setUp() {
        root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try? FileManager.default.createDirectory(at: root.appendingPathComponent("Music"), withIntermediateDirectories: true)
    }

    private func launch() -> AppDataRegistry {
        AppDataRegistry(folder: root.appendingPathComponent("Music"),
                        outsideFiles: root.appendingPathComponent("AppData"),
                        tracked: ["settings.json", "Playlists.json"])
    }

    private func put(_ text: String, _ name: String, in data: AppDataRegistry) throws {
        let registry = data
        try registry.write(Data(text.utf8), to: data.fileURL(name))
    }

    private func onDisk(_ name: String, _ data: AppDataRegistry) -> String? {
        (try? Data(contentsOf: data.fileURL(name))).map { String(decoding: $0, as: UTF8.self) }
    }

    func testASaveWhileTheQuestionIsOpenWaitsAndUndoBringsBackTheLastAppCopy() throws {
        let first = launch()
        try put(#"{"a":1}"#, "settings.json", in: first)
        try Data(#"{"a":2}"#.utf8).write(to: first.fileURL("settings.json"))

        let second = launch()
        XCTAssertEqual(second.changes().map(\.name), ["settings.json"])
        try put(#"{"a":3}"#, "settings.json", in: second)
        XCTAssertEqual(onDisk("settings.json", second), #"{"a":2}"#)

        XCTAssertTrue(second.revert("settings.json"))
        XCTAssertEqual(onDisk("settings.json", second), #"{"a":1}"#)
        XCTAssertTrue(launch().changes().isEmpty)
    }

    func testASaveToAnotherFileWhileTheQuestionIsOpenLandsAfterTheAnswer() throws {
        let first = launch()
        try put(#"{"a":1}"#, "settings.json", in: first)
        try FileManager.default.removeItem(at: first.fileURL("settings.json"))

        let second = launch()
        XCTAssertEqual(second.changes().map(\.name), ["settings.json"])
        try put("[]", "Playlists.json", in: second)
        XCTAssertNil(onDisk("Playlists.json", second))
        second.revert("settings.json")
        XCTAssertEqual(onDisk("Playlists.json", second), "[]")
        XCTAssertEqual(onDisk("settings.json", second), #"{"a":1}"#)
    }

    func testAcceptingADamagedFileKeepsTheGoodBackup() throws {
        let first = launch()
        try put(#"{"a":1}"#, "settings.json", in: first)
        try Data("{ not json".utf8).write(to: first.fileURL("settings.json"))

        let second = launch()
        XCTAssertFalse(second.changes().isEmpty)
        second.snapshot()
        XCTAssertEqual(try String(contentsOf: second.backupURL("settings.json"), encoding: .utf8), #"{"a":1}"#)
        XCTAssertTrue(launch().changes().isEmpty)
    }

    func testFilesNeverSavedByTheAppAreStillWatched() throws {
        let first = launch()
        try Data(#"{"a":1}"#.utf8).write(to: first.fileURL("settings.json"))
        XCTAssertTrue(first.changes().isEmpty)
        try FileManager.default.removeItem(at: first.fileURL("settings.json"))
        XCTAssertEqual(launch().changes().map(\.name), ["settings.json"])
    }

    @MainActor
    func testLibraryFeedsWaitForTheAnswer() throws {
        let first = launch()
        try put(#"{"a":1}"#, "settings.json", in: first)
        try Data(#"{"a":2}"#.utf8).write(to: first.fileURL("settings.json"))

        let second = launch()
        XCTAssertFalse(second.changes().isEmpty)
        let started = Locked(0)
        second.whenAnswered { started.withLock { $0 += 1 } }
        XCTAssertEqual(started.current, 0)
        second.revert("settings.json")
        XCTAssertEqual(started.current, 1)
    }

    func testUndoDropsWhatASavedFileHadLoaded() throws {
        let first = launch()
        try put("[1]", "Playlists.json", in: first)
        try Data("[2]".utf8).write(to: first.fileURL("Playlists.json"))

        let second = launch()
        XCTAssertFalse(second.changes().isEmpty)
        let file = SavedFile<[Int]>(url: second.fileURL("Playlists.json"),
                                    backupURL: second.backupURL("Playlists.json"), format: .json, registry: second)
        XCTAssertEqual(file.value, [2])
        second.revert("Playlists.json")
        XCTAssertEqual(file.value, [1])
    }
}
