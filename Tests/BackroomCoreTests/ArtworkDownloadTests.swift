import Foundation
import Testing
@testable import BackroomCore

struct ArtworkDownloadTests {
    private let mb = 1024 * 1024

    private func outcome(status: Int?, chunks: [Int] = [10], limit: Int = 1000, expected: Int64 = -1,
                 failed: Bool = false) -> ArtworkLimits.Outcome {
        var intake = ArtworkLimits.Intake(limit: limit)
        if intake.start(status: status, expected: expected) {
            for size in chunks {
                guard intake.add(Data(repeating: 1, count: size)) else { break }
            }
        }
        return intake.finish(failed: failed)
    }

    @Test func limits() {
        #expect(ArtworkLimits.motionBytes >= 40 * mb, "a minute-long 1200-pixel motion cover still downloads")
        #expect(ArtworkLimits.motionBytes <= 128 * mb, "a motion cover download stops by 128 MB")
        #expect(ArtworkLimits.motionBytes > ArtworkLimits.stillBytes, "a motion cover may be bigger than a still cover")
        #expect((5...30).contains(ArtworkLimits.coverTimeout), "a Library cover address that stops answering gives up within 30 s")
        #expect(ArtworkLimits.playlistBytes >= 256 * 1024, "a playlist of 500 pieces still downloads")
        #expect(ArtworkLimits.playlistBytes <= 2 * mb, "a playlist download stops by 2 MB")
    }

    @Test func motionVideo() {
        #expect(ArtworkLimits.motionVariantSide == 1200, "motion cover variants are picked up to 1200 pixels")
        #expect(ArtworkLimits.isMotionVideo(width: 1200, height: 1200), "a 1200x1200 motion cover is kept")
        #expect(ArtworkLimits.isMotionVideo(width: 1080, height: 1440), "a tall 1080x1440 motion cover is kept")
        #expect(ArtworkLimits.isMotionVideo(width: 2400, height: 1800), "a motion cover twice the variant limit is kept")
        #expect(!(ArtworkLimits.isMotionVideo(width: 2401, height: 100)), "a motion cover wider than twice the variant limit is refused")
        #expect(!(ArtworkLimits.isMotionVideo(width: 100, height: 2401)), "a motion cover taller than twice the variant limit is refused")
        #expect(!(ArtworkLimits.isMotionVideo(width: 3840, height: 2160)), "a 4K motion cover is refused")
        #expect(!(ArtworkLimits.isMotionVideo(width: 16384, height: 16384)), "a 16384x16384 motion cover is refused")
        #expect(!(ArtworkLimits.isMotionVideo(width: 0, height: 1200)), "a motion cover with no width is refused")
        #expect(!(ArtworkLimits.isMotionVideo(width: 1200, height: -1)), "a motion cover with a negative height is refused")
        #expect(!(ArtworkLimits.isMotionVideo(width: .nan, height: 1200)), "a motion cover whose width is not a number is refused")
        #expect(!(ArtworkLimits.isMotionVideo(width: .infinity, height: 1200)), "a motion cover of endless width is refused")
    }

    @Test func playlistAddress() {
        let master = URL(string: "https://mvod.itunes.apple.com/itunes-assets/a/b/master.m3u8")!
        func address(_ line: String, _ base: URL = master) -> String? {
            ArtworkLimits.playlistAddress(line, relativeTo: base)?.absoluteString
        }
        #expect(address("720/index.m3u8") == "https://mvod.itunes.apple.com/itunes-assets/a/b/720/index.m3u8", "a relative variant resolves next to the playlist")
        #expect(address("  P1_720.m3u8 \t") == "https://mvod.itunes.apple.com/itunes-assets/a/b/P1_720.m3u8", "spaces around a playlist line are dropped")
        #expect(address("/other/video.mp4") == "https://mvod.itunes.apple.com/other/video.mp4", "a root-relative line keeps the playlist's host")
        #expect(address("https://cdn.example.com/x/video.mp4") == "https://cdn.example.com/x/video.mp4", "a full https line is kept")
        #expect(address("http://cdn.example.com/x/video.mp4") == nil, "a full plain http line is dropped")
        #expect(address("//cdn.example.com/x/video.mp4") == "https://cdn.example.com/x/video.mp4", "a scheme-relative line takes the playlist's https")
        #expect(address("file:///etc/passwd") == nil, "a file line is dropped")
        #expect(address("FILE:///private/var/mobile/Containers/Data/Application/x/Documents/Favorites.json") == nil, "an upper-case file line is dropped")
        #expect(address("data:video/mp4;base64,AAAAIGZ0eXBpc29t") == nil, "a data line is dropped")
        #expect(address("ftp://example.com/video.mp4") == nil, "an ftp line is dropped")
        #expect(address("javascript:alert(1)") == nil, "a script line is dropped")
        #expect(address("#EXT-X-BYTERANGE:1000@0") == nil, "a tag line is not an address")
        #expect(address("") == nil, "an empty line is not an address")
        #expect(address("   ") == nil, "a blank line is not an address")
        #expect(address("video.mp4", URL(string: "file:///tmp/master.m3u8")!) == nil, "a line read from a file playlist is dropped")
    }

    @Test func slowDrip() {
        #expect(ArtworkLimits.coverTotal > ArtworkLimits.coverTimeout, "a cover download has longer in all than one pause")
        #expect(ArtworkLimits.coverTotal <= 120, "a cover download ends within two minutes in all")
        var drip = ArtworkLimits.Intake(limit: 1000, within: 60, from: 100)
        let started = drip.start(status: 200, expected: -1, at: 110)
        #expect(started, "an answer that starts inside the total time is read")
        var kept = 0
        var at: TimeInterval = 110
        while drip.add(Data([1]), at: at) {
            kept += 1
            at += 19
        }
        #expect(kept == 3, "a host sending a byte every 19 s (under the 20 s pause limit) is cut once 60 s have passed in all")
        let dripped = drip.finish(failed: true, cancelled: true)
        #expect(dripped == .refused, "a download cut at its total time gives nothing")
        #expect(!(dripped.isWorthRetrying), "a download cut at its total time is not fetched again at once")
        var late = ArtworkLimits.Intake(limit: 1000, within: 60, from: 0)
        let lateStart = late.start(status: 200, expected: -1, at: 61)
        #expect(!lateStart, "an answer whose head comes after the total time is not read")
        #expect(late.finish(failed: true, cancelled: true) == .refused, "an answer that came after the total time gives nothing")
        var quick = ArtworkLimits.Intake(limit: 1000, within: 60, from: 0)
        let quickStart = quick.start(status: 200, expected: -1, at: 1)
        let quickAdd = quick.add(Data([1, 2]), at: 60)
        #expect(quickStart && quickAdd, "an answer that ends right at the total time is kept")
        #expect(quick.finish(failed: false) == .data(Data([1, 2])), "an answer inside the total time gives its bytes")
        var endless = ArtworkLimits.Intake(limit: 1000)
        let endlessStart = endless.start(status: 200, expected: -1, at: 0)
        let endlessAdd = endless.add(Data([1]), at: 1_000_000)
        #expect(endlessStart && endlessAdd, "with no total time a slow answer is read")
    }

    @Test func outcomes() {
        #expect(outcome(status: 200) == .data(Data(repeating: 1, count: 10)), "a good answer gives its bytes")
        #expect(!(outcome(status: 200).isWorthRetrying), "a good answer is not fetched again")
        #expect(outcome(status: 503) == .failed, "a 503 answer is a failure worth another try")
        #expect(outcome(status: 500).isWorthRetrying, "a 500 answer is tried again")
        #expect(outcome(status: 599).isWorthRetrying, "a 599 answer is tried again")
        #expect(outcome(status: 404) == .refused, "a 404 page is refused")
        #expect(!(outcome(status: 404).isWorthRetrying), "a 404 page is not fetched again")
        #expect(!(outcome(status: 403).isWorthRetrying), "a 403 page is not fetched again")
        #expect(!(outcome(status: 410).isWorthRetrying), "a 410 page is not fetched again")
        #expect(!(outcome(status: 304).isWorthRetrying), "a 304 answer is not fetched again")
        #expect(!(outcome(status: nil).isWorthRetrying), "an answer that is not HTTP is not fetched again")
        #expect(outcome(status: 200, expected: 5000) == .refused, "an answer announcing more than the limit is refused")
        #expect(!(outcome(status: 200, expected: 5000, failed: true).isWorthRetrying), "an answer refused for its announced size stays refused after the cancel")
        #expect(outcome(status: 200, chunks: [600, 600]) == .refused, "an answer that grows past the limit is refused")
        #expect(!(outcome(status: 200, chunks: [600, 600], failed: true).isWorthRetrying), "an answer stopped at the limit is not fetched again")
        #expect(outcome(status: 503, failed: true).isWorthRetrying, "a 503 answer stays worth another try after the cancel")
        #expect(outcome(status: 200, failed: true) == .failed, "an answer cut off by a network error is a failure worth another try")
        var silent = ArtworkLimits.Intake(limit: 1000)
        let answer1 = silent.finish(failed: true)
        #expect(answer1 == .failed, "a network error before any answer is a failure worth another try")
        var empty = ArtworkLimits.Intake(limit: 1000)
        let answer2 = empty.finish(failed: false)
        #expect(!(answer2.isWorthRetrying), "a download that ends with no answer and no error is not fetched again")
        #expect(ArtworkLimits.Outcome.data(Data([1])).data == Data([1]), "a good answer hands over its bytes")
        #expect(ArtworkLimits.Outcome.refused.data == nil, "a refused answer hands over nothing")
        #expect(ArtworkLimits.Outcome.failed.data == nil, "a failed download hands over nothing")
    }
}
