import Foundation
import Testing
@testable import BackroomCore

struct SingleSongBatchTests {
    private func catalog(_ id: String, host: String) -> MediaItem {
        MediaItem(id: id, title: id, artistName: "A", albumTitle: "B", albumArtistName: nil, duration: 200,
                  artworkURL: nil,
                  source: .catalogTrack(provider: "itunes", trackID: id, streamURL: URL(string: "https://\(host)/x.m4v")!))
    }

    @Test func aLoneVideoSaysWhy() {
        let video = catalog("video", host: "video-ssl.itunes.apple.com")
        #expect(DownloadPlan.loneRefusal([video], automatic: false) == DownloadPlan.previewText,
                "one music video asked for alone says it is only Apple's 30-second preview")
    }

    @Test func aVideoInABatchStaysQuiet() {
        let song = catalog("song", host: "audio-ssl.itunes.apple.com")
        let video = catalog("video", host: "video-ssl.itunes.apple.com")
        let other = catalog("other", host: "video-ssl.itunes.apple.com")
        #expect(DownloadPlan.loneRefusal([song, video], automatic: false) == nil, "a video inside an album download is skipped quietly")
        #expect(DownloadPlan.loneRefusal([video, other], automatic: false) == nil, "two videos are not one video asked for alone")
        #expect(DownloadPlan.loneRefusal([video], automatic: true) == nil, "Auto Download never toasts")
        #expect(DownloadPlan.loneRefusal([song], automatic: false) == nil, "a song downloads")
    }
}
