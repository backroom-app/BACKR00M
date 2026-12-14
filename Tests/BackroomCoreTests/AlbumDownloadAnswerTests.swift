import Foundation
import Testing
@testable import BackroomCore

struct AlbumDownloadAnswerTests {
    @Test func nothingStartedShowsTheRealPhase() {
        let answer = AlbumDownloadAnswer(started: nil, [.offline, .downloading(0.5)])
        #expect(answer.phase == .downloading && answer.shown == .downloading, "a running song makes the album downloading")
        #expect(answer.tap == .cancel, "a tap while songs download cancels")
        #expect(answer.fraction == 0.75, "the ring counts saved songs whole and running ones by their progress")
    }

    @Test func startedLookHoldsUntilDone() {
        let estimating = AlbumDownloadAnswer(started: .estimating, [.notDownloaded])
        #expect(estimating.shown == .estimating, "a tapped album keeps the spinning ring before any song starts")
        #expect(estimating.tap == .cancel, "a tap during the spin cancels")
        let done = AlbumDownloadAnswer(started: .downloading, [.offline, .offline])
        #expect(done.shown == .downloaded && done.tap == .confirmRemove, "a started download that finished shows the check and offers removal")
    }

    @Test func idleAlbumStarts() {
        let answer = AlbumDownloadAnswer(started: nil, [.notDownloaded, .skipped])
        #expect(answer.shown == .idle && answer.tap == .start, "an album with nothing saved offers the arrow")
        #expect(answer.fraction == 0, "skipped songs do not fill the ring")
    }

    @Test func settlesOnlyWhenAStartedDownloadStops() {
        #expect(AlbumDownloadAnswer.settles(.downloading, from: .downloading, to: .downloaded), "a started download that ends settles")
        #expect(AlbumDownloadAnswer.settles(.downloading, from: .downloading, to: .idle), "a started download that fails settles")
        #expect(!AlbumDownloadAnswer.settles(.estimating, from: .idle, to: .downloading), "a download that just began does not settle")
        #expect(!AlbumDownloadAnswer.settles(nil, from: .downloading, to: .downloaded), "nothing started, nothing to settle")
    }
}
