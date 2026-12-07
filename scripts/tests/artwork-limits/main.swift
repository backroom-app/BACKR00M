import Foundation

var failed = false
@MainActor func expect<T: Equatable>(_ actual: T, _ expected: T, _ what: String) {
    if actual != expected { print("FAIL \(what): got \(actual), expected \(expected)"); failed = true }
}

final class Pulls: @unchecked Sendable {
    var count = 0
}

struct CountedBytes: AsyncSequence, Sendable {
    typealias Element = UInt8
    let total: Int
    let pulls: Pulls

    struct AsyncIterator: AsyncIteratorProtocol {
        let total: Int
        let pulls: Pulls

        mutating func next() async -> UInt8? {
            if pulls.count >= total { return nil }
            pulls.count += 1
            return UInt8(truncatingIfNeeded: pulls.count)
        }
    }

    func makeAsyncIterator() -> AsyncIterator { AsyncIterator(total: total, pulls: pulls) }
}

func collected(_ total: Int, limit: Int, expected: Int64 = -1) async -> (data: Data?, pulled: Int) {
    let pulls = Pulls()
    let data = try? await ArtworkLimits.collect(CountedBytes(total: total, pulls: pulls), limit: limit, expected: expected)
    return (data ?? nil, pulls.count)
}

let mb = 1024 * 1024

expect(ArtworkLimits.stillBytes >= 16 * mb, true, "a 3000x3000 cover of about 16 MB still downloads")
expect(ArtworkLimits.stillBytes <= 32 * mb, true, "a still cover download stops by 32 MB")

expect(ArtworkLimits.canDecode(width: 1, height: 1), true, "a 1x1 cover decodes")
expect(ArtworkLimits.canDecode(width: 3000, height: 3000), true, "a 3000x3000 cover decodes")
expect(ArtworkLimits.canDecode(width: 6000, height: 6000), true, "a 6000x6000 scan decodes")
expect(ArtworkLimits.canDecode(width: 10000, height: 5000), true, "a 50-megapixel wide picture decodes")
expect(ArtworkLimits.canDecode(width: 16384, height: 16384), false, "a 16384x16384 picture (1 GB once decoded) is refused")
expect(ArtworkLimits.canDecode(width: 8000, height: 8000), false, "a 64-megapixel picture is refused")
expect(ArtworkLimits.canDecode(width: 12001, height: 100), false, "a picture wider than 12000 is refused")
expect(ArtworkLimits.canDecode(width: 100, height: 12001), false, "a picture taller than 12000 is refused")
expect(ArtworkLimits.canDecode(width: 0, height: 3000), false, "a picture with no width is refused")
expect(ArtworkLimits.canDecode(width: 3000, height: -1), false, "a picture with a negative height is refused")
expect(ArtworkLimits.canDecode(width: nil, height: 3000), false, "a picture whose width can't be read is refused")
expect(ArtworkLimits.canDecode(width: 3000, height: nil), false, "a picture whose height can't be read is refused")
expect(ArtworkLimits.canDecode(width: Int.max, height: Int.max), false, "a picture with absurd sides is refused")
expect(ArtworkLimits.mostPixels * 4 <= 256 * mb, true, "the largest picture allowed decodes to at most 256 MB")

expect(ArtworkLimits.lockScreenPixels >= 1560, true, "the lock-screen cover fills the 1170x1560 lyric frame")
expect(ArtworkLimits.lockScreenPixels <= 2048, true, "the lock-screen cover is decoded small")
expect(ArtworkLimits.isLockScreenCover(width: 1560, height: 1560), true, "a 1560x1560 cached cover is kept")
expect(ArtworkLimits.isLockScreenCover(width: 1400, height: 1400), true, "a 1400x1400 cached cover is kept")
expect(ArtworkLimits.isLockScreenCover(width: 1170, height: 1560), true, "a tall cached cover is kept")
expect(ArtworkLimits.isLockScreenCover(width: 1561, height: 10), false, "a cached cover wider than the lock screen is made again")
expect(ArtworkLimits.isLockScreenCover(width: 16384, height: 16384), false, "a full-size cached cover from an older build is made again")
expect(ArtworkLimits.isLockScreenCover(width: 0, height: 0), false, "an empty cached cover is made again")
expect(ArtworkLimits.isLockScreenCover(width: nil, height: nil), false, "a cached cover that is not a picture is made again")

expect(ArtworkLimits.isGoodAnswer(status: 200), true, "a 200 answer is read")
expect(ArtworkLimits.isGoodAnswer(status: 203), true, "a 203 answer is read")
expect(ArtworkLimits.isGoodAnswer(status: 299), true, "a 299 answer is read")
expect(ArtworkLimits.isGoodAnswer(status: 199), false, "a 199 answer is refused")
expect(ArtworkLimits.isGoodAnswer(status: 304), false, "a 304 answer is refused")
expect(ArtworkLimits.isGoodAnswer(status: 404), false, "a 404 page is refused")
expect(ArtworkLimits.isGoodAnswer(status: 500), false, "a 500 page is refused")
expect(ArtworkLimits.isGoodAnswer(status: nil), false, "an answer that is not HTTP is refused")

expect(ArtworkLimits.fits(expected: -1, limit: 10), true, "an answer of unknown length is read up to the limit")
expect(ArtworkLimits.fits(expected: 10, limit: 10), true, "an answer of exactly the limit is read")
expect(ArtworkLimits.fits(expected: 11, limit: 10), false, "an answer longer than the limit is refused before reading")

expect(ArtworkLimits.isWebAddress(URL(string: "https://is1-ssl.mzstatic.com/a/600x600bb.jpg")), true, "an https cover address is fetched")
expect(ArtworkLimits.isWebAddress(URL(string: "http://example.com/cover.png")), true, "an http cover address is fetched")
expect(ArtworkLimits.isWebAddress(URL(string: "HTTPS://example.com/cover.png")), true, "an upper-case https address is fetched")
expect(ArtworkLimits.isWebAddress(URL(string: "file:///etc/passwd")), false, "a file address is not fetched")
expect(ArtworkLimits.isWebAddress(URL(string: "data:image/png;base64,iVBORw0KGgo=")), false, "a data address is not fetched")
expect(ArtworkLimits.isWebAddress(URL(string: "ftp://example.com/cover.png")), false, "an ftp address is not fetched")
expect(ArtworkLimits.isWebAddress(URL(string: "https:///cover.png")), false, "an address with no host is not fetched")
expect(ArtworkLimits.isWebAddress(nil), false, "no address is not fetched")

let small = await collected(5, limit: 10)
expect(small.data, Data([1, 2, 3, 4, 5]), "a short answer is read whole")
let exact = await collected(10, limit: 10)
expect(exact.data?.count, 10, "an answer of exactly the limit is read whole")
let over = await collected(11, limit: 10)
expect(over.data == nil, true, "an answer one byte over the limit is dropped")
let long = await collected(1_000_000, limit: 1000)
expect(long.data == nil, true, "an answer far over the limit is dropped")
expect(long.pulled <= 1001, true, "an answer far over the limit stops being read just past the limit")
let announced = await collected(1_000_000, limit: 1000, expected: 2000)
expect(announced.data == nil, true, "an answer announcing more than the limit is dropped")
expect(announced.pulled, 0, "an answer announcing more than the limit is not read at all")
let empty = await collected(0, limit: 10)
expect(empty.data, Data(), "an empty answer reads as empty")

exit(failed ? 1 : 0)
