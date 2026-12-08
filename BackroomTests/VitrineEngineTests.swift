import XCTest
import UIKit
@testable import Backroom

/// Exercises the transplanted Vitrine Objective-C engine directly:
/// name normalization, HLS stream picking, a live Apple Music animated-cover
/// lookup, and the fluid-fallback renderer. No taps, no device — the sim runs it.
final class VitrineEngineTests: XCTestCase {

    // MARK: - Pure steps (SGMotionCatalog.m)

    func testEditionSharesNameKey() {
        XCTAssertEqual(SGMotionNameKey("Midnights (3am Edition)"), SGMotionNameKey("Midnights"))
        XCTAssertEqual(SGMotionNameKey("Midnights (3am Edition)"), "midnights")
        XCTAssertNotEqual(SGMotionNameKey("Renaissance"), SGMotionNameKey("Midnights"))
    }

    func testSearchNameDropsEdition() {
        XCTAssertEqual(SGMotionSearchName("Midnights (3am Edition)"), "Midnights")
        XCTAssertEqual(SGMotionSearchName("Midnights - 2011 Remaster"), "Midnights")
    }

    func testStreamPickChoosesAtOrAbovePixels() {
        let master = """
        #EXTM3U
        #EXT-X-STREAM-INF:RESOLUTION=320x240,CODECS="avc1.42c01e"
        low.m3u8
        #EXT-X-STREAM-INF:RESOLUTION=960x720,CODECS="avc1.42c01e"
        mid.m3u8
        #EXT-X-STREAM-INF:RESOLUTION=1920x1440,CODECS="hvc1.1.6.L93.B0"
        hi.m3u8
        """
        XCTAssertEqual(SGMotionStreamIn(master, 700), "mid.m3u8")
        XCTAssertEqual(SGMotionStreamIn(master, 2000), "hi.m3u8")
    }

    func testWholeFileNeedsSingleURI() {
        XCTAssertEqual(SGMotionWholeFileIn("#EXTM3U\nseg0.ts\n"), "seg0.ts")
        XCTAssertNil(SGMotionWholeFileIn("#EXTM3U\nseg0.ts\nseg1.ts\n"))
    }

    // MARK: - Word timing + lead line (Swift ports of KaraokeTiming.m)

    func testLeadLineIsEarliestStillSung() {
        let lines = [
            VitrineLyricLine(startMs: 0, endMs: 4000, text: "a", wordTimes: nil),
            VitrineLyricLine(startMs: 4000, endMs: 9000, text: "b", wordTimes: nil),
        ]
        XCTAssertEqual(vitrineLeadLine(lines, ms: -1), -1)
        XCTAssertEqual(vitrineLeadLine(lines, ms: 1000), 0)
        XCTAssertEqual(vitrineLeadLine(lines, ms: 5000), 1)
        XCTAssertEqual(vitrineLeadLine(lines, ms: 20000), 1)
    }

    func testWordEstimateCoversLineSpan() {
        let times = VitrineWordTiming.estimateWords(line: "hello world", startMs: 1000, gapMs: 4000)
        XCTAssertEqual(times.count, 2)
        XCTAssertEqual(times.first?.start, 1000)
        XCTAssertLessThanOrEqual(times.last?.end ?? 0, 5000)
    }

    // MARK: - Live Apple Music catalog (network)

    func testLiveAnimatedCoverResolves() throws {
        // Live catalog check: skipped unless VITRINE_LIVE=1 (same pattern
        // as the package's ARTISTGRID_LIVE) so offline/CI runs stay green.
        try XCTSkipUnless(ProcessInfo.processInfo.environment["VITRINE_LIVE"] == "1",
                          "Live Apple Music catalog test; run with VITRINE_LIVE=1")
        let exp = expectation(description: "animated cover")
        var result: URL?
        SGMotionAlbumCover("Taylor Swift", "Midnights", SGMotionShape.tall, 700) { file in
            result = file
            exp.fulfill()
        }
        wait(for: [exp], timeout: 180)
        let file = try XCTUnwrap(result, "Midnights has an Apple Music animated cover; nil means the catalog path is broken")
        XCTAssertTrue(FileManager.default.fileExists(atPath: file.path))
        let bytes = (try? FileManager.default.attributesOfItem(atPath: file.path)[.size] as? NSNumber)?.intValue ?? 0
        XCTAssertGreaterThan(bytes, 100_000, "expected a real multi-MB motion file, got \(bytes) bytes")
    }

    // MARK: - Fluid fallback renderer (CPU)

    func testFluidClipRendersSmall() throws {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 64, height: 64))
        let cover = renderer.image { ctx in
            UIColor.systemPurple.setFill()
            ctx.fill(CGRect(origin: .zero, size: CGSize(width: 64, height: 64)))
        }
        let cg = try XCTUnwrap(cover.cgImage)
        let out = FileManager.default.temporaryDirectory.appendingPathComponent("vitrine-test-fluid.mp4")
        try? FileManager.default.removeItem(at: out)
        XCTAssertTrue(SGFluidClipWrite(out, cg, CGSize(width: 240, height: 320)))
        XCTAssertTrue(FileManager.default.fileExists(atPath: out.path))
    }
}
