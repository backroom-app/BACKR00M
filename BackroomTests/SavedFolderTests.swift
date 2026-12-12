import XCTest
@testable import Backroom

final class SavedFolderTests: XCTestCase {
    private struct Note: Codable, Sendable, Equatable {
        var title: String
        var number: Int
    }

    private func scratch() -> URL {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        addTeardownBlock {
            Work.io.flushBlocking()
            try? FileManager.default.removeItem(at: folder)
        }
        return folder
    }

    private func relaunched(_ folder: URL) -> SavedFolder<Note> {
        Work.io.flushBlocking()
        return SavedFolder<Note>(directory: folder)
    }

    func testSaveThenValueReturnsIt() {
        let folder = SavedFolder<Note>(directory: scratch())
        folder.save(Note(title: "a", number: 1), as: "a.json")
        XCTAssertEqual(folder.value("a.json"), Note(title: "a", number: 1))
        XCTAssertTrue(folder.exists("a.json"))
        XCTAssertNil(folder.value("missing.json"))
        XCTAssertFalse(folder.exists("missing.json"))
    }

    func testValueAfterRelaunchReadsTheFileFromDisk() {
        let directory = scratch()
        let first = SavedFolder<Note>(directory: directory)
        first.save(Note(title: "kept", number: 7), as: "n.json")
        let second = relaunched(directory)
        XCTAssertEqual(second.value("n.json"), Note(title: "kept", number: 7))
        XCTAssertTrue(second.exists("n.json"))
    }

    func testFileLandsUnderTheGivenNameWithStableJSON() throws {
        let directory = scratch()
        let folder = SavedFolder<Note>(directory: directory)
        let note = Note(title: "x y", number: 3)
        folder.save(note, as: "Some Name.json")
        Work.io.flushBlocking()
        let target = directory.appendingPathComponent("Some Name.json")
        XCTAssertEqual(folder.url("Some Name.json"), target)
        XCTAssertEqual(try Data(contentsOf: target), try StableJSON.encoder().encode(note))
        let names = try FileManager.default.contentsOfDirectory(atPath: directory.path)
        XCTAssertEqual(names, ["Some Name.json"])
    }

    func testFilesWrittenByTodaysCodeStillLoad() throws {
        let directory = scratch()
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try Data(#"{"number":9,"title":"old"}"#.utf8).write(to: directory.appendingPathComponent("old.json"))
        XCTAssertEqual(SavedFolder<Note>(directory: directory).value("old.json"), Note(title: "old", number: 9))
    }

    func testRemoveDeletesTheFile() {
        let directory = scratch()
        let folder = SavedFolder<Note>(directory: directory)
        folder.save(Note(title: "a", number: 1), as: "a.json")
        folder.save(Note(title: "b", number: 2), as: "b.json")
        Work.io.flushBlocking()
        folder.remove("a.json")
        XCTAssertNil(folder.value("a.json"))
        XCTAssertFalse(folder.exists("a.json"))
        Work.io.flushBlocking()
        XCTAssertFalse(FileManager.default.fileExists(atPath: directory.appendingPathComponent("a.json").path))
        let second = relaunched(directory)
        XCTAssertNil(second.value("a.json"))
        XCTAssertEqual(second.value("b.json"), Note(title: "b", number: 2))
    }

    func testSaveAfterRemoveBringsTheFileBack() {
        let directory = scratch()
        let folder = SavedFolder<Note>(directory: directory)
        folder.save(Note(title: "a", number: 1), as: "a.json")
        folder.remove("a.json")
        folder.save(Note(title: "again", number: 2), as: "a.json")
        XCTAssertEqual(relaunched(directory).value("a.json"), Note(title: "again", number: 2))
    }

    func testRemoveAllEmptiesTheFolder() {
        let directory = scratch()
        let folder = SavedFolder<Note>(directory: directory)
        for n in 0..<5 { folder.save(Note(title: "n\(n)", number: n), as: "n\(n).json") }
        Work.io.flushBlocking()
        folder.removeAll()
        XCTAssertNil(folder.value("n0.json"))
        XCTAssertFalse(folder.exists("n3.json"))
        Work.io.flushBlocking()
        let left = (try? FileManager.default.contentsOfDirectory(atPath: directory.path)) ?? []
        XCTAssertEqual(left, [])
        let second = relaunched(directory)
        for n in 0..<5 { XCTAssertNil(second.value("n\(n).json")) }
    }

    func testSavesAfterRemoveAllStillWork() {
        let directory = scratch()
        let folder = SavedFolder<Note>(directory: directory)
        folder.save(Note(title: "a", number: 1), as: "a.json")
        Work.io.flushBlocking()
        folder.removeAll()
        Work.io.flushBlocking()
        folder.save(Note(title: "b", number: 2), as: "b.json")
        XCTAssertEqual(relaunched(directory).value("b.json"), Note(title: "b", number: 2))
    }

    func testManyThreadsSavingOneNameLeaveOneOfTheirValues() {
        let directory = scratch()
        let folder = SavedFolder<Note>(directory: directory)
        DispatchQueue.concurrentPerform(iterations: 200) { n in
            folder.save(Note(title: "n", number: n), as: "one.json")
        }
        let inMemory = folder.value("one.json")
        XCTAssertNotNil(inMemory)
        XCTAssertTrue((0..<200).contains(inMemory?.number ?? -1))
        let onDisk = relaunched(directory).value("one.json")
        XCTAssertNotNil(onDisk)
        XCTAssertTrue((0..<200).contains(onDisk?.number ?? -1))
    }

    func testLastSaveWinsAfterManyThreadsSaved() {
        let directory = scratch()
        let folder = SavedFolder<Note>(directory: directory)
        DispatchQueue.concurrentPerform(iterations: 200) { n in
            folder.save(Note(title: "n", number: n), as: "one.json")
        }
        folder.save(Note(title: "last", number: 999), as: "one.json")
        XCTAssertEqual(folder.value("one.json"), Note(title: "last", number: 999))
        XCTAssertEqual(relaunched(directory).value("one.json"), Note(title: "last", number: 999))
    }

    func testManyThreadsSavingDifferentNamesKeepEveryFile() {
        let directory = scratch()
        let folder = SavedFolder<Note>(directory: directory)
        DispatchQueue.concurrentPerform(iterations: 100) { n in
            folder.save(Note(title: "n", number: n), as: "f\(n).json")
        }
        let second = relaunched(directory)
        for n in 0..<100 { XCTAssertEqual(second.value("f\(n).json"), Note(title: "n", number: n), "f\(n)") }
    }

    func testCorruptFileReadsAsNilWithoutCrashing() throws {
        let directory = scratch()
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try Data("{ not json".utf8).write(to: directory.appendingPathComponent("bad.json"))
        try Data().write(to: directory.appendingPathComponent("empty.json"))
        try Data(#"{"title":"no number"}"#.utf8).write(to: directory.appendingPathComponent("partial.json"))
        let folder = SavedFolder<Note>(directory: directory)
        XCTAssertNil(folder.value("bad.json"))
        XCTAssertNil(folder.value("empty.json"))
        XCTAssertNil(folder.value("partial.json"))
        folder.save(Note(title: "fixed", number: 1), as: "bad.json")
        XCTAssertEqual(relaunched(directory).value("bad.json"), Note(title: "fixed", number: 1))
    }

    func testMissingFolderReadsAsNil() {
        let folder = SavedFolder<Note>(directory: scratch())
        XCTAssertNil(folder.value("a.json"))
        XCTAssertFalse(folder.exists("a.json"))
        folder.remove("a.json")
        folder.removeAll()
        Work.io.flushBlocking()
    }

    func testSaveMadeRightAfterRemoveAllSurvivesAnOlderQueuedWrite() {
        let directory = scratch()
        let folder = SavedFolder<Note>(directory: directory)
        let hold = Dispatch.DispatchSemaphore(value: 0)
        Work.io.write { hold.wait() }
        folder.save(Note(title: "old", number: 1), as: "a.json")
        folder.removeAll()
        folder.save(Note(title: "new", number: 2), as: "a.json")
        hold.signal()
        XCTAssertEqual(folder.value("a.json"), Note(title: "new", number: 2))
        XCTAssertEqual(relaunched(directory).value("a.json"), Note(title: "new", number: 2))
    }
}
