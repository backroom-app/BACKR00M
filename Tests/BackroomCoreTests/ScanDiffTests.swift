import Foundation
import Testing
@testable import BackroomCore

struct ScanDiffTests {
    let music = "/private/var/mobile/Containers/Data/Application/NEW/Documents/Music"

    func row(_ modified: TimeInterval = 5, version: Int = 6, file: Bool = true) -> ScanDiff.Row {
        ScanDiff.Row(fileBacked: file, version: version, modified: modified)
    }

    func plan(_ files: [String], _ rows: [String: ScanDiff.Row], modified: TimeInterval = 5) -> ScanDiff.Plan {
        ScanDiff.plan(files: files, modified: Dictionary(uniqueKeysWithValues: files.map { ($0, modified) }),
                      rows: rows, version: 6, key: { SongKey.rowKey(path: $0) })
    }

    @Test func unchangedFileIsNotParsedAgain() {
        let a = music + "/a.mp3"
        #expect(plan([a], [a: row()]) == ScanDiff.Plan(toParse: [], removed: []), "a file the library already read, unchanged, is left alone")
    }

    @Test func changedOrNewFileIsParsed() {
        let a = music + "/a.mp3", b = music + "/b.mp3"
        #expect(plan([a, b], [a: row(4)]).toParse == [a, b], "a rewritten file and a new file are read")
        #expect(plan([a], [a: row(version: 5)]).toParse == [a], "a row from an older database version is read again")
    }

    @Test func removedFileIsRemoved() {
        let a = music + "/a.mp3", gone = music + "/gone.mp3"
        let p = plan([a], [a: row(), gone: row(), "module.x:1": row(file: false), "catalog.1": row()])
        #expect(p.removed == [gone], "only a file row whose file is no longer found is listed removed")
        let rows = ["\(a)": "a", gone: "gone", "catalog.1": "c"]
        let out = ScanDiff.applying(removed: p.removed, upserted: [:], to: rows, fileExists: { $0 == a })
        #expect(out == [a: "a", "catalog.1": "c"], "a really removed file leaves the library")
    }

    @Test func applyingKeepsWhatStillExists() {
        let a = music + "/a.mp3", b = music + "/b.mp3"
        let out = ScanDiff.applying(removed: [a], upserted: [b: "new b", "catalog.9": "c9"], to: [a: "a", b: "b"],
                                    fileExists: { $0 == a || $0 == b })
        #expect(out == [a: "a", b: "new b"], "a file back on disk stays, a new read replaces its row, a row deleted meanwhile is not brought back")
    }
}
