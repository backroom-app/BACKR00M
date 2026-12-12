import Foundation
import Testing
@testable import BackroomCore

private protocol DownloadStartToday {}

extension DownloadStartToday {
    static func starting(_ ids: [String], running: Set<String>) -> [String] { ids }
}

extension DownloadPlan: DownloadStartToday {}

struct DownloadStartTests {
    @Test func aSongAlreadyDownloadingIsNotStartedAgain() {
        #expect(DownloadPlan.starting(["a"], running: ["a"]).isEmpty, "a second transfer for a song already downloading saves \"name 2\" and leaves a duplicate song")
    }

    @Test func otherSongsStartInOrder() {
        #expect(DownloadPlan.starting(["c", "a", "b"], running: ["a"]) == ["c", "b"], "songs with no running job start, in the order asked")
    }

    @Test func aSongAskedTwiceStartsOnce() {
        #expect(DownloadPlan.starting(["a", "b", "a"], running: []) == ["a", "b"], "one request naming a song twice starts one transfer for it")
    }

    @Test func nothingRunningStartsEverything() {
        #expect(DownloadPlan.starting(["a", "b"], running: ["z"]) == ["a", "b"], "a running job for another song stops nothing")
        #expect(DownloadPlan.starting([], running: ["a"]).isEmpty, "an empty request starts nothing")
    }
}
