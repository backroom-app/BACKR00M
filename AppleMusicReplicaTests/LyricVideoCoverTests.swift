import UIKit
import XCTest
@testable import Backroom

final class LyricVideoCoverTests: XCTestCase {
    private func tempFolder() throws -> URL {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder
    }

    func testAnErrorPageIsNeverSavedAsACover() async throws {
        let folder = try tempFolder()
        defer { try? FileManager.default.removeItem(at: folder) }
        let page = folder.appendingPathComponent("art.jpg")
        try Data("<html><body>404 Not Found</body></html>".utf8).write(to: page)
        let saved = try tempFolder()
        defer { try? FileManager.default.removeItem(at: saved) }
        let cover = await LyricVideoStore.coverFile(trackID: "t", artURL: page, in: saved)
        XCTAssertNil(cover)
        XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: saved.path), [])
    }

    func testARealPictureIsSavedAsTheCover() async throws {
        let folder = try tempFolder()
        defer { try? FileManager.default.removeItem(at: folder) }
        let art = folder.appendingPathComponent("art.jpg")
        let image = UIGraphicsImageRenderer(size: CGSize(width: 4, height: 4)).image { context in
            UIColor.gray.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 4, height: 4))
        }
        try XCTUnwrap(image.jpegData(compressionQuality: 0.9)).write(to: art)
        let saved = try tempFolder()
        defer { try? FileManager.default.removeItem(at: saved) }
        let cover = await LyricVideoStore.coverFile(trackID: "t", artURL: art, in: saved)
        XCTAssertNotNil(cover)
    }
}
