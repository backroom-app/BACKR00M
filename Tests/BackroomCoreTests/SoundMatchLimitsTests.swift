import Foundation
import Testing
@testable import BackroomCore

struct SoundMatchLimitsTests {
    @Test func limits() {
        let mb = 1_000_000
        #expect(SoundMatchLimits.shouldDecode(seconds: 240, bytes: 9 * mb), "a four-minute MP3 is checked")
        #expect(SoundMatchLimits.shouldDecode(seconds: 19 * 60, bytes: 200 * mb), "a 19-minute WAV is checked")
        #expect(SoundMatchLimits.shouldDecode(seconds: 9 * 60, bytes: 600 * mb), "a nine-minute 24-bit/192 kHz WAV is checked")
        #expect(SoundMatchLimits.shouldDecode(seconds: 20 * 60, bytes: 40 * mb), "a song of exactly 20 minutes is checked")
        #expect(!(SoundMatchLimits.shouldDecode(seconds: 21 * 60, bytes: 40 * mb)), "a file over 20 minutes is skipped")
        #expect(!(SoundMatchLimits.shouldDecode(seconds: 3 * 3600, bytes: 10 * mb)), "a three-hour low-bitrate file is skipped")
        #expect(!(SoundMatchLimits.shouldDecode(seconds: 24 * 3600, bytes: 86 * mb)), "a 24-hour 8 kbps file is skipped")
        #expect(!(SoundMatchLimits.shouldDecode(seconds: 240, bytes: 2_000 * mb)), "a 2 GB file is skipped")
        #expect(!(SoundMatchLimits.shouldDecode(seconds: nil, bytes: 9 * mb)), "a file with no length is skipped")
        #expect(!(SoundMatchLimits.shouldDecode(seconds: .nan, bytes: 9 * mb)), "a file whose length is not a number is skipped")
        #expect(!(SoundMatchLimits.shouldDecode(seconds: .infinity, bytes: 9 * mb)), "a file of endless length is skipped")
        #expect(!(SoundMatchLimits.shouldDecode(seconds: 0, bytes: 9 * mb)), "an empty file is skipped")
        #expect(!(SoundMatchLimits.shouldDecode(seconds: 240, bytes: nil)), "a file whose size can't be read is skipped")
        #expect(!(SoundMatchLimits.shouldDecode(seconds: 240, bytes: 0)), "a zero-byte file is skipped")

        let rate = 22_050.0
        let frames = SoundMatchLimits.mostFrames(sampleRate: rate)
        #expect(frames >= Int(20 * 60 * rate), "the frame limit holds a whole 20-minute song")
        #expect(frames <= Int(22 * 60 * rate), "the frame limit stops a file that runs past its stated length")
        #expect(frames * 2 * MemoryLayout<Float>.size < 256 * mb, "one decoded file stays under 256 MB")

        #expect(SoundMatchLimits.shouldTry(after: 0), "a pair never tried is checked")
        #expect(SoundMatchLimits.shouldTry(after: 1), "a pair that failed once gets one more try")
        #expect(!(SoundMatchLimits.shouldTry(after: 2)), "a pair that failed twice is not tried again")
        #expect(!(SoundMatchLimits.shouldTry(after: 7)), "a pair that failed many times is not tried again")

        #expect(!(SoundMatchLimits.lengthsTooFarApart(240, 240)), "two copies of one length are decoded")
        #expect(!(SoundMatchLimits.lengthsTooFarApart(240, 242.5)), "copies inside the 2.5 s same-length window are decoded")
        #expect(!(SoundMatchLimits.lengthsTooFarApart(243, 240)), "copies 3 s apart are still decoded")
        #expect(SoundMatchLimits.lengthsTooFarApart(240, 243.01), "copies more than 3 s apart are not decoded")
        #expect(SoundMatchLimits.lengthsTooFarApart(45, 240), "an intro and a full song are not decoded")
        #expect(!(SoundMatchLimits.lengthsTooFarApart(.nan, 240)), "a length that is not a number still decodes")
        #expect(!(SoundMatchLimits.lengthsTooFarApart(240, .infinity)), "an endless length still decodes")

        let savedTimes: [String: TimeInterval] = ["/a.m4a": 100, "/b.m4a": 200, "/c.m4a": 300]
        let nowTimes: [String: TimeInterval] = ["/a.m4a": 100, "/b.m4a": 250, "/d.m4a": 400]
        #expect(SoundMatchLimits.rewritten(["/a.m4a", "/b.m4a", "/d.m4a"], now: nowTimes) { savedTimes[$0] } == ["/b.m4a"], "only a known file with a new modification time counts as rewritten")
        #expect(SoundMatchLimits.rewritten(["/d.m4a"], now: nowTimes) { savedTimes[$0] } == [], "a file the library never had is not rewritten")
        #expect(SoundMatchLimits.rewritten(["/c.m4a"], now: nowTimes) { savedTimes[$0] } == ["/c.m4a"], "a known file whose time can no longer be read counts as rewritten")
        #expect(SoundMatchLimits.rewritten([], now: nowTimes) { savedTimes[$0] } == [], "no files, nothing rewritten")
    }
}
