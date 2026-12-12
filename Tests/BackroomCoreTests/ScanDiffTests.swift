import Foundation
import Testing
@testable import BackroomCore

struct ScanDiffTests {
    let music = "/private/var/mobile/Containers/Data/Application/NEW/Documents/Music"

    func row(_ modified: TimeInterval = 5, version: Int? = 6, file: Bool = true) -> ScanDiff.Row {
        ScanDiff.Row(fileBacked: file, version: version, modified: modified)
    }

    func plan(_ files: [String], _ rows: [String: ScanDiff.Row], modified: TimeInterval = 5) -> ScanDiff.Plan {
        ScanDiff.plan(files: files, modified: Dictionary(uniqueKeysWithValues: files.map { ($0, modified) }),
                      rows: rows, version: 6, key: { SongKey.rowKey(path: $0) })
    }

    @Test func rowWithNoVersionIsParsedAgain() {
        let a = music + "/a.mp3"
        #expect(plan([a], [a: row(version: nil)]) == ScanDiff.Plan(toParse: [a], removed: []), "a row saved before versions were recorded is read again")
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

    func scan(found files: [String], rows: [String: String], exists: Set<String>) -> [String: String] {
        let facts = rows.mapValues { _ in row() }
        let p = plan(files, facts)
        var upserted: [String: String] = [:]
        for file in p.toParse { upserted[SongKey.rowKey(path: file)] = "read " + file }
        return ScanDiff.applying(removed: p.removed, upserted: upserted, to: rows,
                                 fileExists: { exists.contains(SongKey.filePath($0)) })
    }

    @Test func twoSpellingsOfOneFileAreOneRow() {
        let short = "/var/mobile/Containers/Data/Application/NEW/Documents/Music/a.mp3"
        let full = "/private" + short
        #expect(SongKey.rowKey(path: short) == SongKey.rowKey(path: full), "/var and /private/var name one row")
        let p = plan([short], [SongKey.rowKey(path: full): row()])
        #expect(p == ScanDiff.Plan(toParse: [], removed: []), "a file found under /var is the row saved under /private/var: nothing removed, nothing read again")
        let out = scan(found: [short], rows: [SongKey.rowKey(path: full): "saved"], exists: [full])
        #expect(out == [SongKey.rowKey(path: full): "saved"], "the library keeps one row for the file, not two")
    }

    @Test func reinstallKeepsOneRow() {
        let docs = "/var/mobile/Containers/Data/Application/NEW/Documents"
        let old = "/var/mobile/Containers/Data/Application/OLD/Documents/Music/a.mp3"
        let found = docs + "/Music/a.mp3"
        let moved = SongKey.rebased(path: old, id: SongKey.localID(path: old), documents: docs)
        #expect(moved?.id == SongKey.localID(path: found), "a row from the old install takes the id a scan of the new folder gives")
        guard let moved else { return }
        let out = scan(found: [found], rows: [SongKey.rowKey(path: moved.path): "saved"], exists: [SongKey.filePath(found)])
        #expect(out.count == 1 && out.values.first == "saved", "after a reinstall the song is one row, kept as saved")
    }

    @Test func savedRowFromAnEarlierRebaseGetsTheLiveID() {
        let docs = "/var/mobile/Containers/Data/Application/NEW/Documents"
        let live = "/private" + docs + "/Music/a.mp3"
        let oldID = "local./private/var/mobile/Containers/Data/Application/OLD/Documents/Music/a.mp3"
        #expect(SongKey.rebased(path: live, id: oldID, documents: docs) == SongKey.Place(path: live, id: SongKey.localID(path: live)), "a row already moved to the new folder but still carrying the old install's id gets the live id")
    }
}
