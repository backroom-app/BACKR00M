import UIKit
import XCTest
@testable import Backroom

final class ImageStoreTests: XCTestCase {
    private func key(_ name: String, _ pixels: Int = 10, _ variant: ImageVariant = .plain) -> ImageKey {
        ImageKey(source: .id(name), pixels: pixels, variant: variant)
    }

    private func payload(_ cost: Int) -> ImagePayload {
        ImagePayload(object: NSObject(), cost: cost)
    }

    func testEvictsTheLeastRecentlyUsedEntry() {
        let store = ImageStore(costLimit: 10)
        store.put(payload(4), for: key("a"))
        store.put(payload(4), for: key("b"))
        XCTAssertNotNil(store.cached(key("a")))
        store.put(payload(4), for: key("c"))
        XCTAssertNil(store.cached(key("b")))
        XCTAssertNotNil(store.cached(key("a")))
        XCTAssertNotNil(store.cached(key("c")))
    }

    func testKeepsTheNewestEntryEvenWhenTooBig() {
        let store = ImageStore(costLimit: 1)
        store.put(payload(5), for: key("a"))
        XCTAssertNotNil(store.cached(key("a")))
    }

    func testLargestFollowsEviction() {
        let store = ImageStore(costLimit: 8)
        store.put(payload(4), for: key("a", 20))
        store.put(payload(4), for: key("a", 10))
        store.put(payload(4), for: key("b", 1))
        XCTAssertEqual(store.largest(.id("a"), .plain)?.pixels, 10)
    }

    func testRemoveDropsEverySizeAndVariantOfASource() {
        let store = ImageStore(costLimit: 100)
        store.put(payload(1), for: key("a", 10))
        store.put(payload(1), for: key("a", 20, .bar))
        store.put(payload(1), for: key("b", 10))
        store.remove(.id("a"))
        XCTAssertNil(store.cached(key("a", 10)))
        XCTAssertNil(store.cached(key("a", 20, .bar)))
        XCTAssertNil(store.largest(.id("a"), .plain))
        XCTAssertNotNil(store.cached(key("b", 10)))
    }

    func testDecodeCapsTheLongEdge() throws {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let image = UIGraphicsImageRenderer(size: CGSize(width: 100, height: 50), format: format).image { context in
            UIColor.gray.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 100, height: 50))
        }
        let data = try XCTUnwrap(image.pngData())
        let decoded = try XCTUnwrap(ImageStore.decode(data, maxPixel: 10))
        XCTAssertEqual(decoded.size.width * decoded.scale, 10)
        XCTAssertEqual(decoded.size.height * decoded.scale, 5)
        XCTAssertNil(ImageStore.decode(Data([0, 1, 2]), maxPixel: 10))
    }

    func testSourceFromURL() {
        XCTAssertEqual(ImageSource(URL(fileURLWithPath: "/tmp/a.jpg")), .file("/tmp/a.jpg"))
        let remote = URL(string: "https://x.test/a.jpg")!
        XCTAssertEqual(ImageSource(remote), .remote(remote))
    }

    func testPayloadCostIsAtLeastOne() {
        XCTAssertEqual(payload(0).cost, 1)
    }

    func testLoadRunningDuringARemoveDoesNotPutThePictureBack() async {
        let store = ImageStore(costLimit: 100)
        let gate = AsyncStream.makeStream(of: Void.self)
        let started = AsyncStream.makeStream(of: Void.self)
        let held = gate.stream
        let old = store.start(key("a")) {
            started.continuation.yield()
            for await _ in held {}
            return ImageResult(ImagePayload(object: NSObject(), cost: 1), from: .decode)
        }
        for await _ in started.stream { break }
        store.remove(.id("a"))
        let fresh = store.start(key("a")) { nil }
        gate.continuation.finish()
        _ = await old.value
        let freshPayload = await fresh.value
        XCTAssertNil(freshPayload)
        XCTAssertNil(store.cached(key("a")))
    }

    func testOnlyARealLoadCountsAsAMissAndAStoredAnswerAsAHit() async {
        let store = ImageStore(costLimit: 100)
        XCTAssertNil(store.cached(key("a")))
        XCTAssertNil(store.largest(.id("b"), .plain))
        XCTAssertEqual(store.row.misses, 0)
        _ = await store.load(key("a")) { ImageResult(ImagePayload(object: NSObject(), cost: 1), from: .decode) }
        XCTAssertEqual(store.row.misses, 1)
        XCTAssertEqual(store.row.hits, 0)
        _ = await store.start(key("a")) { nil }.value
        XCTAssertEqual(store.row.hits, 1)
    }
}
