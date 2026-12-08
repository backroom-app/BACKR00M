import XCTest
@testable import Backroom

final class PreloadStoreTests: XCTestCase {
    func testFileNameIsStableAcrossLaunches() {
        XCTAssertEqual(PreloadStore.stableStem("abc"),
                       "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad")
    }

    func testFolderIsInsideCachesNotDocuments() {
        let caches = URL.cachesDirectory.standardizedFileURL.path
        let documents = URL.documentsDirectory.standardizedFileURL.path
        let folder = PreloadStore.folder.standardizedFileURL.path
        XCTAssertTrue(folder.hasPrefix(caches + "/"))
        XCTAssertFalse(folder.hasPrefix(documents + "/"))
    }
}
