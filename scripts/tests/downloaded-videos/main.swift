import Foundation

var failures = 0
func check(_ ok: Bool, _ name: String) {
    if !ok { print("FAIL \(name)"); failures += 1 }
}

let remap = ["itunes.vid": "/Docs/Carti/04 - EVIL J0RDAN.m4a", "itunes.song": "/Docs/Carti/35 - EVIL J0RDAN.mp3"]
let videoRows = ["itunes.vid": true, "itunes.song": false]
let ids = DownloadedVideos.localIDs(remap: remap, isVideo: { videoRows[$0] == true }, localID: { "local." + $0 })

check(ids == ["local./Docs/Carti/04 - EVIL J0RDAN.m4a"], "a downloaded music video is known by its file")
check(!ids.contains("local./Docs/Carti/35 - EVIL J0RDAN.mp3"), "the downloaded song is not a video")
check(DownloadedVideos.localIDs(remap: remap, isVideo: { _ in false }, localID: { $0 }).isEmpty, "no videos, nothing marked")

check(DownloadedVideos.countsAsDuplicate(isVideo: false), "songs are checked for duplicates")
check(!DownloadedVideos.countsAsDuplicate(isVideo: true), "a music video is never a duplicate of its song")

if failures == 0 { print("downloaded videos ok") }
exit(failures == 0 ? 0 : 1)
