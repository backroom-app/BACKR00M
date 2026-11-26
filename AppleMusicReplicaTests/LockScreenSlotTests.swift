import XCTest
@testable import Backroom

final class LockScreenSlotTests: XCTestCase {
    private func pick(_ motion: Bool, _ own: Bool, _ pending: Bool,
                      _ video: String?, _ cover: String?) -> String {
        switch LockScreenSlot<String>.resolve(motionReady: motion, lyricsOwn: own, lyricsPending: pending,
                                              lyricVideo: { video }, cover: { cover }) {
        case .lyricVideo(let v): return "video \(v)"
        case .cover(let c): return "cover \(c)"
        case .pendingLyrics: return "pending"
        case .empty: return "empty"
        }
    }

    func testSlotTable() {
        XCTAssertEqual(pick(true, true, true, "v", "c"), "video v")
        XCTAssertEqual(pick(true, true, true, nil, "c"), "cover c")
        XCTAssertEqual(pick(false, true, true, "v", "c"), "cover c")
        XCTAssertEqual(pick(false, true, true, "v", nil), "video v")
        XCTAssertEqual(pick(false, true, true, nil, nil), "pending")
        XCTAssertEqual(pick(false, false, false, "v", "c"), "cover c")
        XCTAssertEqual(pick(false, false, true, nil, nil), "pending")
        XCTAssertEqual(pick(false, false, false, nil, nil), "empty")
    }

    func testVideoAskedAtMostOnce() {
        var calls = 0
        _ = LockScreenSlot<String>.resolve(motionReady: true, lyricsOwn: true, lyricsPending: true,
                                           lyricVideo: { calls += 1; return nil }, cover: { nil })
        XCTAssertEqual(calls, 1)
        calls = 0
        _ = LockScreenSlot<String>.resolve(motionReady: true, lyricsOwn: false, lyricsPending: true,
                                           lyricVideo: { calls += 1; return nil }, cover: { nil })
        XCTAssertEqual(calls, 0)
    }
}
