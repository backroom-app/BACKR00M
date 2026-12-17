import XCTest
import UIKit
@testable import Backroom

@MainActor
final class NowPlayingArtworkTests: XCTestCase {
    private func cover(_ color: UIColor, in folder: URL, name: String) throws -> URL {
        let image = UIGraphicsImageRenderer(size: CGSize(width: 20, height: 20)).image { context in
            color.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 20, height: 20))
        }
        let url = folder.appendingPathComponent(name)
        try XCTUnwrap(image.pngData()).write(to: url)
        return url
    }

    private func song(_ id: String, cover: URL, file: URL) -> MediaItem {
        MediaItem(id: id, title: "Song", artistName: "Artist", albumTitle: "Album", albumArtistName: "Artist",
                  duration: 200, artworkURL: cover,
                  source: .localFile(fileURL: file),
                  discNumber: 1, trackNumber: 1, genre: nil, year: nil)
    }

    private func isBlue(_ image: UIImage?) -> Bool {
        guard let cg = image?.cgImage,
              let data = cg.dataProvider?.data, let bytes = CFDataGetBytePtr(data) else { return false }
        let alphaFirst = [.first, .premultipliedFirst, .noneSkipFirst].contains(cg.alphaInfo)
        let little = cg.bitmapInfo.contains(.byteOrder32Little)
        let offset = (cg.height / 2) * cg.bytesPerRow + (cg.width / 2) * (cg.bitsPerPixel / 8)
        let px = (0..<4).map { Int(bytes[offset + $0]) }
        let rgb: [Int]
        switch (alphaFirst, little) {
        case (true, true): rgb = [px[2], px[1], px[0]]
        case (true, false): rgb = [px[1], px[2], px[3]]
        case (false, true): rgb = [px[3], px[2], px[1]]
        case (false, false): rgb = [px[0], px[1], px[2]]
        }
        return rgb[2] > 200 && rgb[0] < 60
    }

    func testNewCoverForTheSameSongReplacesTheLockScreenArt() async throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let id = UUID().uuidString
        let file = folder.appendingPathComponent("\(id).m4a")
        try Data().write(to: file)
        let red = song(id, cover: try cover(.red, in: folder, name: "red.png"), file: file)
        let blue = song(id, cover: try cover(.blue, in: folder, name: "blue.png"), file: file)
        let store = NowPlayingArtworkStore.shared
        _ = await store.prepare(for: red)
        _ = await store.prepare(for: blue)
        let art = store.artwork(for: blue, cover: Covers.shown(for: blue, audioGone: false))?.image(at: CGSize(width: 20, height: 20))
        XCTAssertTrue(isBlue(art))
    }
}
