import Foundation
import Testing
@testable import BackroomCore

struct PlayedSourceTests {
    let applePreview = URL(string: "https://audio-ssl.itunes.apple.com/itunes-assets/AudioPreview125/v4/aa/bb/song.plus.aac.p.m4a")!
    let deezerPreview = URL(string: "https://cdns-preview-d.dzcdn.net/stream/c-abc-3.mp3")!
    let video = URL(string: "https://video-ssl.itunes.apple.com/itunes-assets/Video116/v4/x/y/clip.m4v")!
    let youtube = URL(string: "https://rr3---sn-abc.googlevideo.com/videoplayback?itag=140")!

    @Test func catalogPreviewsAreNeverPlayback() {
        #expect(PreviewAudio.isPreview(applePreview))
        #expect(PreviewAudio.isPreview(deezerPreview))
        #expect(PreviewAudio.isPreview(URL(string: "https://is1-ssl.mzstatic.com/AudioPreview/x.m4a")!))
        #expect(!PreviewAudio.mayPlay(applePreview, musicVideo: false),
                "a song never plays Apple's 30-second preview (owner #45)")
    }

    @Test func musicVideosAndFullSongsPlay() {
        #expect(!PreviewAudio.isPreview(video))
        #expect(PreviewAudio.mayPlay(video, musicVideo: true), "music videos are the one place Apple audio plays")
        #expect(PreviewAudio.mayPlay(applePreview, musicVideo: true), "a music video's own Apple clip is the owner's one exception")
        #expect(PreviewAudio.mayPlay(youtube, musicVideo: false))
        #expect(PreviewAudio.mayPlay(URL(fileURLWithPath: "/var/mobile/Song.m4a"), musicVideo: false))
        #expect(!PreviewAudio.isPreview(URL(string: "https://example.com/AudioPreviewless/song.mp3")!))
    }

    @Test func aThirtySecondFileForALongSongIsAPreview() {
        #expect(PreviewAudio.isPreviewLength(30, expected: 200))
        #expect(PreviewAudio.isPreviewLength(29.9, expected: nil) == false, "with no known length nothing is refused")
        #expect(!PreviewAudio.isPreviewLength(30, expected: 31), "a short song is not a preview of itself")
        #expect(!PreviewAudio.isPreviewLength(190, expected: 200))
        #expect(!PreviewAudio.isPreviewLength(nil, expected: 200))
    }

    @Test func trackInfoNamesWhereTheSoundCameFrom() {
        #expect(PlayedSource(kind: .module(name: "YouTube Music"), address: youtube).label == "YouTube Music")
        #expect(PlayedSource(kind: .file, address: URL(fileURLWithPath: "/a.m4a")).label == "File on this iPhone")
        #expect(PlayedSource(kind: .web, address: youtube).label == "rr3---sn-abc.googlevideo.com")
        #expect(PlainReason.playFailure(PreviewRefused(), provider: nil, online: true) == "Only a 30-second preview was found for this song.")
    }
}
