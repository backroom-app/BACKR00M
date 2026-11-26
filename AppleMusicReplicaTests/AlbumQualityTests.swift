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
}
