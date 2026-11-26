import AVFoundation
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

    func testSavedQualityKeyIgnoresTheAppFolderMove() {
        func song(_ app: String) -> MediaItem {
            let url = URL(fileURLWithPath: "/var/mobile/Containers/Data/Application/\(app)/Documents/Music/A/B/1.flac")
            return MediaItem(id: DatabaseStore.localID(url), title: "One", artistName: "A", albumTitle: "B",
                             albumArtistName: nil, duration: 200, artworkURL: nil, source: .localFile(fileURL: url),
                             dateAdded: Date(timeIntervalSince1970: 1_000))
        }
        XCTAssertEqual(AlbumQualityScanner.key([song("OLD")]), AlbumQualityScanner.key([song("NEW")]))
    }

    func testEveryAACVariantIsLabelledAAC() {
        for id in [kAudioFormatMPEG4AAC, kAudioFormatMPEG4AAC_HE, kAudioFormatMPEG4AAC_HE_V2, kAudioFormatMPEG4AAC_LD,
                   kAudioFormatMPEG4AAC_ELD, kAudioFormatMPEG4AAC_ELD_SBR, kAudioFormatMPEG4AAC_ELD_V2] {
            let format = AudioFileFormat(formatID: id, formatFlags: 0, bitsPerChannel: 0, sampleRate: 44_100,
                                         fileExtension: "m4a")
            XCTAssertEqual(format.codec, "AAC")
        }
    }

    func testFlacBitDepthComesFromItsStreamInfo() {
        let format = AudioFileFormat(formatID: kAudioFormatFLAC, formatFlags: 0, bitsPerChannel: 0, sampleRate: 44_100,
                                     fileExtension: "flac", flacSourceBits: 24)
        XCTAssertEqual(format.bitDepth, 24)
    }
}
