import XCTest
@testable import Backroom

final class AlbumQualityTests: XCTestCase {
    func testHiResOnlyAbove48kHz() {
        XCTAssertEqual(AlbumQualityScanner.losslessLabel(sampleRate: 44_100, bitDepth: 24), "Lossless")
        XCTAssertEqual(AlbumQualityScanner.losslessLabel(sampleRate: 48_000, bitDepth: 24), "Lossless")
        XCTAssertEqual(AlbumQualityScanner.losslessLabel(sampleRate: 44_100, bitDepth: 16), "Lossless")
        XCTAssertEqual(AlbumQualityScanner.losslessLabel(sampleRate: 96_000, bitDepth: 24), "Hi-Res Lossless")
        XCTAssertEqual(AlbumQualityScanner.losslessLabel(sampleRate: 88_200, bitDepth: 16), "Hi-Res Lossless")
    }

    func testTiedFormatsAlwaysPickTheSameLabel() {
        for _ in 0..<20 {
            var counts: [String: Int] = [:]
            for label in ["MP3", "AAC", "OGG"].shuffled() { counts[label] = 3 }
            XCTAssertEqual(AlbumQualityScanner.majorityLabel(counts), "AAC")
        }
        XCTAssertEqual(AlbumQualityScanner.majorityLabel(["MP3": 2, "Lossless": 2]), "Lossless")
        XCTAssertEqual(AlbumQualityScanner.majorityLabel(["MP3": 3, "Lossless": 2]), "MP3")
    }
}
