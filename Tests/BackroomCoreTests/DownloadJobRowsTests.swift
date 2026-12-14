import Foundation
import Testing
@testable import BackroomCore

struct DownloadJobRowsTests {
    private let running = DownloadJobSnapshot(progress: 0.5)
    private let failed = DownloadJobSnapshot(progress: 0.2, failure: .init(kind: .notFound, words: "link expired"))
    private let done = DownloadJobSnapshot(progress: 1, isCompleted: true)

    @Test func runningThenFailedThenFinished() {
        let rows = DownloadJobRows.shown(["d": done, "f": failed, "r": running]) { $0 }
        #expect(rows.map(\.id) == ["r", "f", "d"], "the job log lists running songs first, then failed ones, then finished ones")
    }

    @Test func sameRankSortsByTitle() {
        let titles = ["a": "Zebra", "b": "Apple", "c": "Mango"]
        let rows = DownloadJobRows.shown(["a": running, "b": running, "c": running]) { titles[$0] ?? "" }
        #expect(rows.map(\.id) == ["b", "c", "a"], "songs in the same state are listed by title")
    }

    @Test func sameTitleSortsByID() {
        let rows = DownloadJobRows.shown(["y": running, "x": running]) { _ in "Song" }
        #expect(rows.map(\.id) == ["x", "y"], "two songs with the same title keep one order every time")
    }

    @Test func onlyTwentyFinishedShown() {
        var jobs: [String: DownloadJobSnapshot] = ["r": running, "f": failed]
        for index in 0..<30 { jobs[String(format: "d%02d", index)] = done }
        let rows = DownloadJobRows.shown(jobs) { $0 }
        #expect(rows.count == 22, "every running and failed song shows, finished ones stop at twenty")
        #expect(rows.last?.id == "d19", "the twenty finished songs shown are the first twenty by title")
        #expect(rows.prefix(2).map(\.id) == ["r", "f"], "finished songs never push running or failed ones out")
    }

    @Test func rowCarriesTheJob() {
        let rows = DownloadJobRows.shown(["d": done, "f": failed]) { $0 }
        #expect(rows.first?.job == failed && rows.first?.job.failure?.kind == .notFound, "a failed row keeps its failure kind")
        #expect(rows.last?.job == done, "a finished row keeps its job")
    }

    @Test func failedOutranksCompleted() {
        let both = DownloadJobSnapshot(progress: 1, isCompleted: true, failure: .init(kind: .notFound, words: "gone"))
        #expect(DownloadJobRows.rank(both) == 1, "a job with an error counts as failed even when it is marked completed")
    }
}
