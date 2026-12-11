import Foundation
import Testing
@testable import BackroomCore

struct DownloadedVideosTests {
    @Test func videosAreKnownByFile() {
        let remap = ["itunes.vid": "/Docs/Carti/04 - EVIL J0RDAN.m4a", "itunes.song": "/Docs/Carti/35 - EVIL J0RDAN.mp3"]
        let videoRows = ["itunes.vid": true, "itunes.song": false]
        let ids = DownloadedVideos.localIDs(remap: remap, isVideo: { videoRows[$0] == true }, localID: { "local." + $0 })

        #expect(ids == ["local./Docs/Carti/04 - EVIL J0RDAN.m4a"], "a downloaded music video is known by its file")
        #expect(!ids.contains("local./Docs/Carti/35 - EVIL J0RDAN.mp3"), "the downloaded song is not a video")
        #expect(DownloadedVideos.localIDs(remap: remap, isVideo: { _ in false }, localID: { $0 }).isEmpty, "no videos, nothing marked")

        #expect(DownloadedVideos.countsAsDuplicate(isVideo: false), "songs are checked for duplicates")
        #expect(!DownloadedVideos.countsAsDuplicate(isVideo: true), "a music video is never a duplicate of its song")
    }
}
