import Foundation
import Testing
@testable import BackroomCore

struct DownloadPhaseTests {
    private let failedJob = DownloadJobSnapshot(progress: 0.4, isCompleted: false,
                                                    failure: DownloadFailure(kind: .notFound, words: "link expired"))
    private let runningJob = DownloadJobSnapshot(progress: 0.5, isCompleted: false, failure: nil)
    private let doneJob = DownloadJobSnapshot(progress: 1, isCompleted: true, failure: nil)

    @Test func trackStatus() {
        #expect(TrackDownloadStatus.make(isOffline: false, job: failedJob).isFailed, "a failed download says it failed, not downloading")
        #expect(TrackDownloadStatus.make(isOffline: true, job: failedJob) == .offline, "a song already on the phone never shows failed")
        #expect(TrackDownloadStatus.make(isOffline: false, job: failedJob, skipped: true) == .skipped, "a preview-only video never shows failed")
        #expect(TrackDownloadStatus.make(isOffline: false, job: runningJob) == .downloading(0.5), "a running download is downloading")
        #expect(TrackDownloadStatus.make(isOffline: false, job: doneJob) == .notDownloaded, "a song whose downloaded file was deleted outside the app still shows as downloaded while its finished job is remembered")
        #expect(TrackDownloadStatus.make(isOffline: true, job: nil) == .offline, "a file on disk is offline")
        #expect(TrackDownloadStatus.make(isOffline: false, job: nil, skipped: true) == .skipped, "skipped stays skipped")
    }

    @Test func albumPhase() {
        #expect(AlbumDownloadSummary.phase([.offline, .offline]) == .downloaded, "all offline shows the check")
        #expect(AlbumDownloadSummary.phase([.offline, .notDownloaded]) == .idle, "partly offline still offers download")
        #expect(AlbumDownloadSummary.phase([.offline, .skipped]) == .downloaded, "skipped rows do not block the check")
        #expect(AlbumDownloadSummary.phase([.skipped]) == .idle, "nothing to download is idle")
        #expect(AlbumDownloadSummary.phase([]) == .idle, "empty is idle")
        #expect(AlbumDownloadSummary.phase([.offline, .downloading(0.3)]) == .downloading, "any running download shows progress")
        #expect(AlbumDownloadSummary.phase([.offline, .notDownloaded, .downloading(0.3)]) == .downloading, "running wins over missing")
        #expect(AlbumDownloadSummary.phase([.notDownloaded, TrackDownloadStatus.make(isOffline: false, job: failedJob)]) == .idle, "a failed download goes back to the arrow")
    }

    @Test func albumFailure() {
        let failed = TrackDownloadStatus.make(isOffline: false, job: failedJob)
        #expect(AlbumDownloadSummary.failure([.offline, failed]) == "link expired", "the album names the first song that failed")
        #expect(AlbumDownloadSummary.failure([.offline, .notDownloaded, .skipped]) == nil, "no failure, no mark")
        #expect(AlbumDownloadSummary.fraction([.offline, failed]) == 0.5, "a failed song counts as not saved")
    }

    @Test func fractionsAndTaps() {
        #expect(AlbumDownloadSummary.fraction([]) == 1.0, "empty is full")
        #expect(AlbumDownloadSummary.fraction([.offline, .notDownloaded]) == 0.5, "half done")
        #expect(AlbumDownloadSummary.fraction([.downloading(0), .offline]) == 0.51, "a started download never reads zero")
        #expect(AlbumDownloadSummary.fraction([.skipped, .offline]) == 1.0, "skipped rows are not counted")

        #expect(AlbumDownloadSummary.tap(.idle) == .start, "the arrow starts the download")
        #expect(AlbumDownloadSummary.tap(.estimating) == .cancel, "the spinner cancels the download")
        #expect(AlbumDownloadSummary.tap(.downloading) == .cancel, "the progress ring cancels the download")
        #expect(AlbumDownloadSummary.tap(.downloaded) == .confirmRemove, "the check asks before removing")
    }

    @Test func shownAndStarted() {
        #expect(AlbumDownloadSummary.shown(started: .downloading, [.offline, .notDownloaded]) == .downloading, "a started download keeps its ring while songs are still missing, however long it takes")
        #expect(AlbumDownloadSummary.shown(started: .downloading, [.offline, .offline]) == .downloaded, "the check shows once every song is on the phone")
        #expect(AlbumDownloadSummary.shown(started: .estimating, [.notDownloaded]) == .estimating, "the spinner holds before the first song starts")
        #expect(AlbumDownloadSummary.shown(started: nil, [.offline, .notDownloaded]) == .idle, "an album not started shows what is on the phone")
        #expect(AlbumDownloadSummary.shown(started: .idle, [.offline, .offline]) == .idle, "removed downloads show the arrow until the files are gone")

        #expect(AlbumDownloadSummary.started(.downloading, from: .downloading, to: .idle) == nil, "every song failed: the arrow comes back instead of a stuck ring")
        #expect(AlbumDownloadSummary.started(.estimating, from: .downloading, to: .downloaded) == nil, "songs copied in a blink show the check")
        #expect(AlbumDownloadSummary.started(.estimating, from: .idle, to: .idle) == .estimating, "the spinner holds until the first song starts")
        #expect(AlbumDownloadSummary.started(.downloading, from: .downloading, to: .downloading) == .downloading, "the ring holds while songs download")
    }

    @Test func statusById() {
        let nobody: (String) -> DownloadJobSnapshot? = { _ in nil }
        let onPhone: (String) -> Bool = { $0 == "saved" }
        let runningJob = self.runningJob
        #expect(TrackDownloadStatus.of(id: "saved", isLocal: false, job: nobody, saved: onPhone) == .offline, "a song saved earlier shows as downloaded after the app is reopened")
        #expect(TrackDownloadStatus.of(id: "other", isLocal: false, job: nobody, saved: onPhone) == .notDownloaded, "a song never saved offers download")
        #expect(TrackDownloadStatus.of(id: "other", isLocal: false, job: { _ in runningJob }, saved: onPhone) == .downloading(0.5), "a running download is seen by id")
        #expect(TrackDownloadStatus.of(id: nil, isLocal: true, job: nobody, saved: onPhone) == .offline, "a library file is downloaded")
        #expect(TrackDownloadStatus.of(id: "saved", isLocal: false, skipped: true, job: nobody, saved: onPhone) == .skipped, "a row still loading is skipped")
    }

    @Test func anUploadIsNeverOnThePhone() {
        let upload = MediaItem(id: "create.1", title: "t", artistName: "a", albumTitle: nil, albumArtistName: nil, duration: nil, artworkURL: nil,
                               source: .createTrack(trackID: "c1"))
        let status = TrackDownloadStatus.of(item: upload, job: { _ in nil }, saved: { _ in false })
        #expect(status == .skipped, "an upload plays from Create's server: no on-the-phone mark, no download arrow")
        #expect(AlbumDownloadSummary.phase([.offline, status]) == .downloaded, "an album is not held waiting for an upload")
    }

    @Test func statusByEveryID() {
        let nobody: (String) -> DownloadJobSnapshot? = { _ in nil }
        let song = MediaItem(id: "search.1", title: "t", artistName: "a", albumTitle: nil, albumArtistName: nil, duration: nil, artworkURL: nil,
                             source: .catalogTrack(provider: "apple", trackID: "track.1", streamURL: URL(string: "https://e.com/s")!))
        #expect(TrackDownloadStatus.of(item: song, job: nobody, saved: { $0 == "track.1" }) == .offline, "a catalog song saved under its track id shows as not downloaded where the same song has another id, though it plays from the phone")
        #expect(TrackDownloadStatus.of(item: song, job: nobody, saved: { $0 == "search.1" }) == .offline, "a catalog song saved under its own id shows as not downloaded")
        #expect(TrackDownloadStatus.of(item: song, job: nobody, saved: { $0 == "other" }) == .notDownloaded, "a catalog song shows as downloaded from another song's file")
    }
}
