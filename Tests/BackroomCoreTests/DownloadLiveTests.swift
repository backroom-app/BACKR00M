import Foundation
import Testing
@testable import BackroomCore

struct DownloadLiveTests {
    @Test func aDownloadYouStartedShowsOnTheLockScreen() {
        #expect(DownloadLive.shows(total: 12, automatic: false), "an album you download shows no Live Activity")
        #expect(DownloadLive.shows(total: 1, automatic: false), "one song you download shows no Live Activity")
        #expect(!DownloadLive.shows(total: 12, automatic: true), "a download the app started by itself puts a Live Activity on the Lock Screen")
        #expect(!DownloadLive.shows(total: 0, automatic: false), "an empty download shows a Live Activity")
    }

    @Test func itCountsTheSongsLeft() {
        #expect(DownloadLive.count(done: 3, failed: 0, of: 12) == "3 of 12", "the Live Activity does not say how many songs are done")
        #expect(DownloadLive.count(done: 3, failed: 2, of: 12) == "5 of 12", "songs that failed are not counted as passed, so the count stalls")
        #expect(abs(DownloadLive.progress(done: 3, failed: 0, of: 12) - 0.25) < 1e-9, "the progress bar does not follow the songs done")
        #expect(DownloadLive.progress(done: 0, failed: 0, of: 0) == 0, "an empty download shows progress")
    }

    @Test func itEndsWhenEverySongIsDoneOrFailed() {
        #expect(!DownloadLive.isOver(done: 11, failed: 0, of: 12), "the Live Activity ends with a song left")
        #expect(DownloadLive.isOver(done: 12, failed: 0, of: 12), "the Live Activity stays after every song downloaded")
        #expect(DownloadLive.isOver(done: 10, failed: 2, of: 12), "the Live Activity stays after the last song failed")
        #expect(DownloadLive.ending(done: 12, failed: 0, of: 12) == "Downloaded 12 songs", "the finished Live Activity does not say every song downloaded")
        #expect(DownloadLive.ending(done: 1, failed: 0, of: 1) == "Downloaded", "one finished song does not say it downloaded")
        #expect(DownloadLive.ending(done: 10, failed: 2, of: 12) == "Downloaded 10 of 12", "the finished Live Activity hides that some songs failed")
        #expect(DownloadLive.ending(done: 0, failed: 3, of: 3) == "Couldn't download", "a download where every song failed says it downloaded")
    }

    @Test func theCoverStaysUnderTheLiveActivityLimit() {
        #expect(DownloadLive.keepsArt(bytes: 1800), "a small cover is left off the Live Activity")
        #expect(!DownloadLive.keepsArt(bytes: 5000), "a cover too big for the Live Activity's 4 KB update is sent, and the update is refused")
        #expect(!DownloadLive.keepsArt(bytes: 0), "an empty cover is sent")
    }
}
