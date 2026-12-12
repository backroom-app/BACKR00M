import Foundation
import Testing
@testable import BackroomCore

struct DownloadPlanTests {
    private func catalog(_ id: String, host: String, provider: String = "itunes") -> MediaItem {
        MediaItem(id: id, title: id, artistName: "A", albumTitle: "B", albumArtistName: nil, duration: 200,
                  artworkURL: nil,
                  source: .catalogTrack(provider: provider, trackID: id, streamURL: URL(string: "https://\(host)/x.m4v")!))
    }

    @Test func previewOnlyVideosAreLeftOut() {
        let song = catalog("song", host: "audio-ssl.itunes.apple.com")
        let video = catalog("video", host: "video-ssl.itunes.apple.com")
        #expect(DownloadPlan.songs([video, song, video]).map(\.id) == ["song"], "a catalog music video is only Apple's 30-second preview, so an album download skips it")
    }

    @Test func trackerVideosStay() {
        let tracker = catalog("t", host: "video-ssl.example.com", provider: "tracker")
        #expect(DownloadPlan.songs([tracker]).count == 1, "a tracker row is the full file, never a preview")
    }

    @Test func aVideoAloneIsRefused() {
        let song = catalog("song", host: "audio-ssl.itunes.apple.com")
        let video = catalog("video", host: "video-ssl.itunes.apple.com")
        let tracker = catalog("t", host: "video-ssl.example.com", provider: "tracker")
        #expect(DownloadPlan.refusal(video) == DownloadPlan.previewText, "downloading one music video would save Apple's 30-second preview (owner, Dec 12: skip music videos)")
        #expect(DownloadPlan.refusal(song) == nil, "a song downloads")
        #expect(DownloadPlan.refusal(tracker) == nil, "a tracker video is the full file")
    }

    @Test func aVideoNeverHoldsBackTheAlbumCheck() {
        let song = catalog("song", host: "audio-ssl.itunes.apple.com")
        let video = catalog("video", host: "video-ssl.itunes.apple.com")
        let saved = { (id: String) in id == "song" }
        let none = { (_: String) -> DownloadJobSnapshot? in nil }
        #expect(TrackDownloadStatus.of(item: video, job: none, saved: saved) == .skipped, "a video the album download skips is not waited for")
        #expect(TrackDownloadStatus.of(item: song, job: none, saved: saved) == .offline)
        let statuses = [song, video].map { TrackDownloadStatus.of(item: $0, job: none, saved: saved) }
        #expect(AlbumDownloadSummary.phase(statuses) == .downloaded, "an album whose songs are saved shows its check, video or not")
    }

    @Test func onlyDownloadsTheUserStartedSayWhatWasMissed() {
        #expect(DownloadPlan.notice(failed: 2, hasStreamingSource: true, automatic: true) == nil, "a background batch the user never started pops no toast")
        #expect(DownloadPlan.notice(failed: 2, hasStreamingSource: true, automatic: false) != nil)
    }

    @Test func noticeSaysWhy() {
        #expect(DownloadPlan.notice(failed: 0, hasStreamingSource: false, automatic: false) == nil, "nothing failed, no toast")
        #expect(DownloadPlan.notice(failed: 3, hasStreamingSource: false, automatic: false) == "No streaming source for 3 songs. Tap to open Modules.", "without a streaming module the toast says so")
        #expect(DownloadPlan.notice(failed: 1, hasStreamingSource: true, automatic: false) == "1 song couldn't be found to download. Tap to open Modules.", "with a module, one missed song is named in the singular")
    }

    @Test func aSongFileOnThePhoneIsAlwaysDownloaded() {
        let file = MediaItem(id: "file", title: "file", artistName: "A", albumTitle: "B", albumArtistName: nil, duration: 200,
                             artworkURL: nil, source: .localFile(fileURL: URL(fileURLWithPath: "/music/a.m4a")))
        let none = { (_: String) -> DownloadJobSnapshot? in nil }
        #expect(TrackDownloadStatus.of(item: file, job: none, saved: { _ in false }) == .offline, "a song file in the library is on the phone, so a Library album of files shows its check (review2-6)")
    }
}
