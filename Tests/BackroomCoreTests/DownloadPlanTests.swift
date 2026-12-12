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

    @Test func noticeSaysWhy() {
        #expect(DownloadPlan.notice(failed: 0, hasStreamingSource: false, automatic: false) == nil, "nothing failed, no toast")
        #expect(DownloadPlan.notice(failed: 3, hasStreamingSource: false, automatic: false) == "No streaming source for 3 songs. Tap to open Modules.", "without a streaming module the toast says so")
        #expect(DownloadPlan.notice(failed: 1, hasStreamingSource: true, automatic: false) == "1 song couldn't be found to download. Tap to open Modules.", "with a module, one missed song is named in the singular")
    }
}
