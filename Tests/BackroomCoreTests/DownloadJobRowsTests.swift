import Foundation
import Testing
@testable import BackroomCore

struct DownloadJobRowsTests {
    private let running = DownloadJobSnapshot(progress: 0.4, isCompleted: false, failure: nil)
    private let failed = DownloadJobSnapshot(progress: 0.2, isCompleted: false,
                                             failure: DownloadFailure(kind: .notFound, words: "link expired"))
    private let finished = DownloadJobSnapshot(progress: 1, isCompleted: true, failure: nil)

    @Test func runningThenFailedThenFinished() {
        let jobs = ["a": finished, "b": failed, "c": running, "d": running]
        let titles = ["a": "Alpha", "b": "Bravo", "c": "Delta", "d": "Charlie"]
        let rows = DownloadJobRows.shown(jobs) { titles[$0] ?? "Song" }
        #expect(rows.map(\.id) == ["d", "c", "b", "a"], "running jobs come first by title, then failed, then finished")
        #expect(rows.first { $0.id == "b" }?.job.failure?.words == "link expired", "a failed row keeps its failure and its words")
    }

    @Test func finishedRowsStopAtTheLimit() {
        var jobs: [String: DownloadJobSnapshot] = [:]
        for index in 0..<30 { jobs[String(format: "f%02d", index)] = finished }
        for index in 0..<25 { jobs[String(format: "r%02d", index)] = running }
        let rows = DownloadJobRows.shown(jobs) { $0 }
        #expect(rows.count == 25 + DownloadJobRows.finishedShown, "every running job shows, finished ones stop at the limit")
        #expect(rows.prefix(25).allSatisfy { $0.id.hasPrefix("r") }, "running jobs are never cut by the finished limit")
        #expect(rows.suffix(DownloadJobRows.finishedShown).map(\.id) == (0..<20).map { String(format: "f%02d", $0) },
                "the finished rows kept are the first by title")
    }

    @Test func rankOfEachJob() {
        #expect(DownloadJobRows.rank(running) == 0, "a running job ranks first")
        #expect(DownloadJobRows.rank(failed) == 1, "a failed job ranks after running ones")
        #expect(DownloadJobRows.rank(finished) == 2, "a finished job ranks last")
        let both = DownloadJobSnapshot(progress: 1, isCompleted: true,
                                       failure: DownloadFailure(kind: .outOfSpace, words: "full"))
        #expect(DownloadJobRows.rank(both) == 1, "a job with a failure counts as failed even when it is marked completed")
    }

    @Test func noJobsNoRows() {
        #expect(DownloadJobRows.shown([:]) { $0 }.isEmpty, "an empty log shows nothing")
    }
}
