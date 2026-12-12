import Foundation
import Testing
@testable import BackroomCore

struct HistoryModelsTests {
    private func roundTrip(_ old: [String], _ new: [String]) -> [String]? {
        ItemDelta(from: old, to: new).applied(to: old)
    }

    @Test func deltaRebuildsTheNewList() {
        let cases: [([String], [String])] = [
            (["a", "b", "c"], ["a", "b", "c"]),
            (["a", "b", "c"], ["a", "c"]),
            (["a", "b", "c"], ["a", "x", "b", "c"]),
            (["a", "b", "c"], ["c", "b", "a"]),
            ([], ["a", "b"]),
            (["a", "b"], []),
            (["a", "b", "a", "b"], ["b", "a", "b", "a", "z"]),
            (["a", "b", "c", "d", "e"], ["e", "a", "x", "c", "y"])
        ]
        for (old, new) in cases {
            #expect(roundTrip(old, new) == new, "a delta from \(old) to \(new) rebuilds the new list")
        }
    }

    @Test func deltaSizeCountsChanges() {
        #expect(ItemDelta(from: ["a", "b"], to: ["a", "b"]).size == 0, "an unchanged list has an empty delta")
        #expect(ItemDelta(from: ["a", "b", "c"], to: ["a", "c"]).size == 1, "one removal is one change")
        #expect(ItemDelta(from: ["a", "b"], to: ["a", "x"]).size == 2, "a replacement is a removal plus an insert")
    }

    @Test func deltaListsAreOrdered() {
        let delta = ItemDelta(from: ["a", "b", "c", "d"], to: ["x", "b", "y", "z"])
        #expect(delta.removed == delta.removed.sorted(by: >), "removals are kept from the back to the front")
        #expect(delta.inserted.map(\.at) == delta.inserted.map(\.at).sorted(), "inserts are kept from the front to the back")
    }

    @Test func removalPastTheEndFails() {
        let delta = ItemDelta(removed: [2], inserted: [])
        #expect(delta.applied(to: ["a", "b"]) == nil, "removing an index equal to the count is refused")
        #expect(delta.applied(to: ["a", "b", "c"]) == [ "a", "b"], "removing the last valid index works")
        #expect(ItemDelta(removed: [-1], inserted: []).applied(to: ["a"]) == nil, "a negative removal index is refused")
    }

    @Test func insertPastTheEndFails() {
        #expect(ItemDelta(removed: [], inserted: [.init(at: 1, id: "x")]).applied(to: ["a"]) == ["a", "x"], "an insert at the count appends")
        #expect(ItemDelta(removed: [], inserted: [.init(at: 2, id: "x")]).applied(to: ["a"]) == nil, "an insert one past the count is refused")
        #expect(ItemDelta(removed: [], inserted: [.init(at: -1, id: "x")]).applied(to: ["a"]) == nil, "a negative insert index is refused")
        #expect(ItemDelta(removed: [], inserted: [.init(at: 0, id: "x")]).applied(to: []) == ["x"], "an insert into an empty list works")
    }

    @Test func unorderedDeltaIsStillApplied() {
        let delta = ItemDelta(removed: [0, 2], inserted: [.init(at: 1, id: "y"), .init(at: 0, id: "x")])
        #expect(delta.applied(to: ["a", "b", "c"]) == ["x", "y", "b"], "removals and inserts apply in the right order whatever order they are stored in")
    }

    @Test func deletedRevisionHasNoName() {
        func header(_ name: String?) -> RevisionHeader {
            RevisionHeader(id: UUID(), playlistID: UUID(), parent: nil, operation: UUID(), at: Date(), chunk: "c", count: 0,
                           name: name, depth: 0, contentHash: "h", sequenceHash: "s", parentChunk: nil)
        }
        #expect(header(nil).isDeleted, "a revision with no name is a deleted playlist")
        #expect(!header("Mix").isDeleted, "a revision with a name is alive")
        #expect(!header("").isDeleted, "an empty name is still a name")
    }

    @Test func newRecordsStartAtTheCurrentSchema() {
        #expect(LibraryIndex().schema == HistorySchema.version, "a new index carries the schema version")
        #expect(LibraryHeads().schema == HistorySchema.version, "new heads carry the schema version")
        let operation = LibraryOperation(id: UUID(), kind: .add, at: Date(), revisions: [], playlists: [], summary: OperationSummary(playlist: "Mix"))
        #expect(operation.schema == HistorySchema.version, "a new operation carries the schema version")
        #expect(operation.summary.added == 0 && operation.summary.removed == 0 && operation.summary.moved == 0, "a new summary counts nothing")
    }

    @Test func operationSurvivesJSON() throws {
        var summary = OperationSummary(playlist: "Mix")
        summary.added = 3
        summary.label = "Before trip"
        var operation = LibraryOperation(id: UUID(), kind: .undo, at: Date(timeIntervalSince1970: 1_800_000_000), revisions: [UUID()], playlists: [UUID()], summary: summary)
        operation.undoneKind = .move
        operation.undoes = UUID()
        let data = try JSONEncoder().encode(operation)
        let back = try JSONDecoder().decode(LibraryOperation.self, from: data)
        #expect(back == operation, "an operation reads back the same after saving")
        #expect(String(decoding: data, as: UTF8.self).contains("\"undo\""), "the kind is saved by name")
    }
}
