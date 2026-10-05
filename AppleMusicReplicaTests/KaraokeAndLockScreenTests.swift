import XCTest
@testable import AppleMusicReplica

/// The spoti.pw feature set's pure logic:
/// - the mic-slider → gain mapping (20% karaoke floor, original detent,
///   vocals-only fade),
/// - the lock-screen active-line rule,
/// - the artist-logo page-JSON parser (fixture taken live from Taylor
///   Swift's artist page — the same JSON the scrape sees).
final class KaraokeAndLockScreenTests: XCTestCase {

    // MARK: KaraokeGainMapping

    func testFloorAtBottomIs20Percent() {
        let gains = KaraokeGainMapping.gains(slider: -1)
        XCTAssertEqual(gains.vocalGain, 0.2, accuracy: 0.001) // spec: "from 20% to 100%"
        XCTAssertEqual(gains.instrumentGain, 1.0, accuracy: 0.001)
    }

    func testMiddleIsOriginalSong() {
        let gains = KaraokeGainMapping.gains(slider: 0)
        XCTAssertEqual(gains.vocalGain, 1.0, accuracy: 0.001)
        XCTAssertEqual(gains.instrumentGain, 1.0, accuracy: 0.001)
    }

    func testDetentSnapsToOriginal() {
        // Inside the detent the slider reads as the original song.
        XCTAssertEqual(KaraokeGainMapping.snapped(value: 0.05), 0)
        XCTAssertEqual(KaraokeGainMapping.snapped(value: -0.07), 0)
        XCTAssertEqual(KaraokeGainMapping.gains(slider: 0.05).vocalGain, 1.0, accuracy: 0.001)
        XCTAssertEqual(KaraokeGainMapping.gains(slider: -0.05).instrumentGain, 1.0, accuracy: 0.001)
        // Outside the detent nothing snaps.
        XCTAssertEqual(KaraokeGainMapping.snapped(value: 0.2), 0.2)
    }

    func testTopIsVocalsOnly() {
        let gains = KaraokeGainMapping.gains(slider: 1)
        XCTAssertEqual(gains.vocalGain, 1.0, accuracy: 0.001)
        XCTAssertEqual(gains.instrumentGain, 0.0, accuracy: 0.001) // "only the voice is left"
    }

    func testMonotonicBelowMiddle() {
        var previous = KaraokeGainMapping.gains(slider: -1).vocalGain
        for t in stride(from: -0.9, through: 0.0, by: 0.1) {
            let current = KaraokeGainMapping.gains(slider: t).vocalGain
            XCTAssertGreaterThanOrEqual(current, previous - 0.0001,
                                        "vocal gain must rise toward the middle")
            previous = current
        }
    }

    func testMonotonicAboveMiddle() {
        var previous = KaraokeGainMapping.gains(slider: 0).instrumentGain
        for t in stride(from: 0.1, through: 1.0, by: 0.1) {
            let current = KaraokeGainMapping.gains(slider: t).instrumentGain
            XCTAssertLessThanOrEqual(current, previous + 0.0001,
                                     "instrument gain must fade toward vocals-only")
            previous = current
        }
    }

    func testClampsOutOfRange() {
        XCTAssertEqual(KaraokeGainMapping.gains(slider: -5).vocalGain,
                       KaraokeGainMapping.gains(slider: -1).vocalGain, accuracy: 0.001)
        XCTAssertEqual(KaraokeGainMapping.gains(slider: 5).instrumentGain, 0, accuracy: 0.001)
    }

    // MARK: Lock-screen active-line selection

    private func lyric(_ t: Double?, _ text: String) -> LyricLine {
        LyricLine(time: t, text: text)
    }

    func testActiveLineFollowsTimestamps() {
        let lyrics = Lyrics(lines: [
            lyric(0, "first"), lyric(10, "second"), lyric(20, "third"),
        ])
        XCTAssertEqual(LyricLockScreenService.activeLineIndex(in: lyrics, at: 0), 0)
        // The 0.08 s early-flip tolerance (shared with the lyrics pane): a
        // tick landing 9.9 lands BEFORE the 10 s line; 9.95 + 0.08 crosses it.
        XCTAssertEqual(LyricLockScreenService.activeLineIndex(in: lyrics, at: 9.9), 0)
        XCTAssertEqual(LyricLockScreenService.activeLineIndex(in: lyrics, at: 9.95), 1)
        XCTAssertEqual(LyricLockScreenService.activeLineIndex(in: lyrics, at: 10.0), 1)
        XCTAssertEqual(LyricLockScreenService.activeLineIndex(in: lyrics, at: 25), 2)
    }

    func testActiveLineNilBeforeFirstLine() {
        let lyrics = Lyrics(lines: [lyric(10, "second")])
        XCTAssertNil(LyricLockScreenService.activeLineIndex(in: lyrics, at: 0))
        XCTAssertEqual(LyricLockScreenService.activeLineIndex(in: lyrics, at: 10), 0)
    }

    func testActiveLinePicksLatestOfOverlapping() {
        // Duet/interleaved lines: the LAST line whose timestamp passed wins.
        let lyrics = Lyrics(lines: [
            lyric(0, "lead"), lyric(2, "backup"), lyric(3, "lead again"),
        ])
        XCTAssertEqual(LyricLockScreenService.activeLineIndex(in: lyrics, at: 2.5), 1)
        XCTAssertEqual(LyricLockScreenService.activeLineIndex(in: lyrics, at: 3.1), 2)
    }

    func testUnsyncedLyricsHaveNoActiveLine() {
        let lyrics = Lyrics(lines: [lyric(nil, "plain text")])
        XCTAssertNil(LyricLockScreenService.activeLineIndex(in: lyrics, at: 100))
    }

    // MARK: Artist logo parser

    /// Live-verified fixture: the exact `"artistLogo"` JSON structure from
    /// Taylor Swift's music.apple.com artist page (ROUND 46 probe).
    private static let logoFixture =
        #"{"someOtherKey":1},"artistLogo":{"dictionary":{"bgColor":"000000","hasP3":false,"height":1264,"# +
        #"textColor1":"ffffff","textColor2":"010c7b","textColor3":"0217ea","# +
        #"textColor4":"032259","url":"https://is1-ssl.mzstatic.com/image/thumb/lPXHgVOK2LRp_AkQZj_K8A/{w}x{h}{c}.{f}","# +
        #"width":4826},"cropStyle":"bb"},"circleArtwork":{"dictionary":{"bgColor":"070706"}}"#

    func testLogoParserExtractsTemplateAndHeight() {
        let (template, height) = AppleArtistPageFetch.parseArtistLogo(Self.logoFixture)
        // URL(string:) percent-encodes the braces — compare the DECODED form
        // (the same string the PNG fill must decode back to).
        XCTAssertEqual(template?.absoluteString.removingPercentEncoding,
                       "https://is1-ssl.mzstatic.com/image/thumb/lPXHgVOK2LRp_AkQZj_K8A/{w}x{h}{c}.{f}")
        XCTAssertEqual(height, 1264)
    }

    func testLogoParserFailsClosedOnAbsence() {
        let (template, height) = AppleArtistPageFetch.parseArtistLogo(#"{"a":1},"circleArtwork":{}"#)
        XCTAssertNil(template)
        XCTAssertNil(height)
    }

    func testMostArtistsHaveNoLogoKey() {
        // The spec's fallback: "everyone else keeps the plain title" — the
        // parser must fail closed for ordinary pages.
        let plainHTML = String(repeating: "<html>…no logo here…</html>", count: 100)
        let (template, height) = AppleArtistPageFetch.parseArtistLogo(plainHTML)
        XCTAssertNil(template)
        XCTAssertNil(height)
    }
}
