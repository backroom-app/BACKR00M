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
        let plan = DownloadPlan.split([video, song, video])
        #expect(plan.songs.map(\.id) == ["song"], "a catalog music video is only Apple's 30-second preview, so an album download skips it")
        #expect(plan.previews.count == 2, "every skipped preview is counted")
    }

    @Test func trackerVideosStay() {
        let tracker = catalog("t", host: "video-ssl.example.com", provider: "tracker")
        #expect(DownloadPlan.split([tracker]).songs.count == 1, "a tracker row is the full file, never a preview")
    }

    @Test func noticeSaysWhy() {
        #expect(DownloadPlan.notice(failed: 0, hasStreamingSource: false) == nil, "nothing failed, no toast")
        let none = DownloadPlan.notice(failed: 3, hasStreamingSource: false)
        #expect(none?.text == "No streaming source for 3 songs. Tap to open Modules.", "without a streaming module the toast says so")
        #expect(none?.opensModules == true, "the toast opens Modules")
        let missed = DownloadPlan.notice(failed: 1, hasStreamingSource: true)
        #expect(missed?.text == "1 song couldn't be found to download. Tap to open Modules.", "with a module, one missed song is named in the singular")
        #expect(missed?.opensModules == true, "a miss still offers Modules, to add another source")
    }
}
