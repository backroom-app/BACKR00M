import XCTest
@testable import AppleMusicReplica

/// The lock-screen active-line rule, the artist-logo page-JSON parser,
/// and the lyric version similarity grouping.
final class KaraokeAndLockScreenTests: XCTestCase {

    // MARK: Lyric similarity grouping

    private func sheet(_ texts: String...) -> Lyrics {
        Lyrics(lines: texts.enumerated().map { i, text in
            LyricLine(time: Double(i) * 5, text: text)
        })
    }

    func testIdenticalSheetsMerge() {
        var a = sheet("hello", "world")
        a.source = "QQ Music"
        var b = sheet("hello", "world")
        b.source = "LRCLIB"
        let grouped = LyricsService.groupCandidates([a, b])
        XCTAssertEqual(grouped.count, 1)
        XCTAssertEqual(grouped[0].source, "QQ Music")
        XCTAssertEqual(grouped[0].altSources, ["LRCLIB"])
    }


    func testDifferentSheetsStaySeparate() {
        var a = sheet("hello darkness my old friend", "ive come to talk with you again")
        a.source = "QQ Music"
        var b = sheet("completely unrelated words here", "nothing in common at all")
        b.source = "LRCLIB"
        let grouped = LyricsService.groupCandidates([a, b])
        XCTAssertEqual(grouped.count, 2)
    }


    func testSimilarityIgnoresCaseAndPunctuation() {
        let a = sheet("Hello, World!")
        let b = sheet("hello world")
        XCTAssertEqual(LyricsService.lyricSimilarity(a, b), 1.0, accuracy: 0.001)
    }


    func testEmptySheetsNeverMatch() {
        XCTAssertEqual(LyricsService.lyricSimilarity(Lyrics(lines: []), Lyrics(lines: [])), 0)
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
