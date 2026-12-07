import Foundation

var failed = false
@MainActor func expect<T: Equatable>(_ actual: T, _ expected: T, _ what: String) {
    if actual != expected { print("FAIL \(what): got \(actual), expected \(expected)"); failed = true }
}

func intake(_ chunks: [Int], limit: Int, status: Int? = 200, expected: Int64 = -1,
            failed: Bool = false) -> (data: Data?, taken: Int, offered: Int) {
    var intake = ArtworkLimits.Intake(limit: limit)
    var taken = 0, offered = 0
    if intake.start(status: status, expected: expected) {
        for size in chunks {
            offered += 1
            guard intake.add(Data(repeating: UInt8(truncatingIfNeeded: offered), count: size)) else { break }
            taken += 1
        }
    }
    return (intake.finish(failed: failed).data, taken, offered)
}

let mb = 1024 * 1024

expect(ArtworkLimits.stillBytes >= 2048 * 2048 * 4 + 2048 + 8192, true, "a 2048x2048 RGBA PNG that does not compress at all (about 16 MB) still downloads")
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
expect(ArtworkLimits.isLockScreenCover(width: 1561, height: 10), true, "a thin cached cover kept at its own size is kept")
expect(ArtworkLimits.isLockScreenCover(width: 2340, height: 1560), true, "a 3:2 cached cover decoded 1560 high is kept")
expect(ArtworkLimits.isLockScreenCover(width: 2341, height: 1561), true, "a cached cover the decode rounded one pixel over is kept")
expect(ArtworkLimits.isLockScreenCover(width: 1920, height: 1080), true, "a 1920x1080 cached cover at its own size is kept")
expect(ArtworkLimits.isLockScreenCover(width: 1562, height: 1562), false, "a cached cover bigger than the lock screen needs is made again")
expect(ArtworkLimits.isLockScreenCover(width: 3000, height: 3000), false, "a full-size 3000x3000 cached cover from an older build is made again")
expect(ArtworkLimits.isLockScreenCover(width: 12001, height: 100), false, "a cached cover over the pixel ceiling is made again")
expect(ArtworkLimits.isLockScreenCover(width: 16384, height: 16384), false, "a full-size cached cover from an older build is made again")
expect(ArtworkLimits.isLockScreenCover(width: 0, height: 0), false, "an empty cached cover is made again")
expect(ArtworkLimits.isLockScreenCover(width: nil, height: nil), false, "a cached cover that is not a picture is made again")

expect(ArtworkLimits.lockScreenSide(width: 3000, height: 3000), 1560, "a square cover decodes at the lock-screen size")
expect(ArtworkLimits.lockScreenSide(width: 1400, height: 1400), 1400, "a small square cover decodes at its own size")
expect(ArtworkLimits.lockScreenSide(width: 1920, height: 1080), 1920, "a 1920x1080 cover decodes at its own size, not shrunk to 1560 wide")
expect(ArtworkLimits.lockScreenSide(width: 3840, height: 2160), 2774, "a 3840x2160 cover decodes 1560 high")
expect(ArtworkLimits.lockScreenSide(width: 2160, height: 3840), 2774, "a tall 2160x3840 cover decodes 1560 wide")
expect(ArtworkLimits.lockScreenSide(width: 3001, height: 2000), 2341, "the long side is rounded up so the short side reaches 1560")
expect(ArtworkLimits.lockScreenSide(width: 12000, height: 1600), 11700, "a long thin cover decodes 1560 high")
expect(ArtworkLimits.lockScreenSide(width: 12000, height: 1000), 12000, "a long thin cover shorter than 1560 decodes at its own size")
expect(ArtworkLimits.lockScreenSide(width: 16384, height: 16384), 1560, "a picture over the ceiling gets the plain lock-screen size")
expect(ArtworkLimits.lockScreenSide(width: nil, height: 100), 1560, "a picture whose width can't be read gets the plain lock-screen size")
expect(ArtworkLimits.lockScreenSide(width: 0, height: 0), 1560, "an empty picture gets the plain lock-screen size")
for (width, height) in [(1560, 1560), (1561, 1561), (3000, 2000), (3001, 2000), (2999, 1999), (4000, 1561), (1561, 4000), (5000, 1700), (7000, 7000), (10000, 5000), (12000, 4166)] {
    let side = ArtworkLimits.lockScreenSide(width: width, height: height)
    let short = Double(side) * Double(min(width, height)) / Double(max(width, height))
    expect(short >= 1560 && short < 1561, true, "a \(width)x\(height) cover decodes with its short side at 1560 (got \(short))")
    expect(ArtworkLimits.isLockScreenCover(width: side, height: Int(short.rounded(.up))), true, "a \(width)x\(height) cover decoded for the lock screen is kept in the cache")
    expect(Double(side) * short <= Double(ArtworkLimits.mostPixels), true, "a \(width)x\(height) cover decodes within the pixel ceiling")
}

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

let short = intake([3, 2], limit: 10)
expect(short.data, Data([1, 1, 1, 2, 2]), "a short answer in two pieces is read whole, in order")
expect(intake([5, 5], limit: 10).data?.count, 10, "an answer of exactly the limit is read whole")
let over = intake([5, 6, 1], limit: 10)
expect(over.data == nil, true, "an answer one byte over the limit is dropped")
expect(over.offered, 2, "reading stops at the piece that passes the limit")
let long = intake(Array(repeating: 16_384, count: 1000), limit: 65_536)
expect(long.data == nil, true, "an answer far over the limit is dropped")
expect(long.offered, 5, "an answer far over the limit stops being read at the first piece past the limit")
let announced = intake([500, 500], limit: 1000, expected: 2000)
expect(announced.data == nil, true, "an answer announcing more than the limit is dropped")
expect(announced.offered, 0, "an answer announcing more than the limit is not read at all")
expect(intake([400, 400], limit: 1000).data?.count, 800, "an answer of unknown length is read up to the limit")
let unknownOver = intake([400, 400, 400, 400], limit: 1000)
expect(unknownOver.data == nil, true, "an answer of unknown length past the limit is dropped")
expect(unknownOver.offered, 3, "an answer of unknown length stops being read at the limit")
let lyingShort = intake([600, 600, 600], limit: 1000, expected: 10)
expect(lyingShort.data == nil, true, "an answer that announces 10 bytes and sends more than the limit is dropped")
expect(lyingShort.offered, 2, "an answer lying about its length stops being read at the limit")
expect(intake([5], limit: 1000, expected: 1000).data?.count, 5, "an answer shorter than it announced keeps what came")
expect(intake([7], limit: 1000, expected: 0).data?.count, 7, "an answer announcing no length keeps what came, up to the limit")
expect(intake([], limit: 10).data, Data(), "an empty answer reads as empty")
expect(intake([0, 3, 0], limit: 3).data?.count, 3, "empty pieces are fine")
let notFound = intake([10], limit: 1000, status: 404)
expect(notFound.data == nil, true, "a 404 page is dropped")
expect(notFound.offered, 0, "a 404 page is not read")
expect(intake([10], limit: 1000, status: 500).data == nil, true, "a 500 page is dropped")
expect(intake([10], limit: 1000, status: 304).data == nil, true, "a 304 answer is dropped")
expect(intake([10], limit: 1000, status: nil).data == nil, true, "an answer that is not HTTP is dropped")
expect(intake([10, 10], limit: 1000, failed: true).data == nil, true, "an answer cut off by a network error is dropped")
expect(intake([1], limit: -1).data == nil, true, "a negative limit takes nothing")
var early = ArtworkLimits.Intake(limit: 100)
expect(early.add(Data([1])), false, "a piece before the answer is refused")
expect(early.finish(failed: false).data == nil, true, "a download that never got an answer gives nothing")
var stopped = ArtworkLimits.Intake(limit: 4)
_ = stopped.start(status: 200, expected: -1)
_ = stopped.add(Data([1, 2, 3, 4, 5]))
expect(stopped.add(Data([1])), false, "a piece after the limit was passed is refused")
expect(stopped.finish(failed: false).data == nil, true, "a download stopped at the limit gives nothing, even when the server closes cleanly")
var twice = ArtworkLimits.Intake(limit: 100)
_ = twice.start(status: 200, expected: -1)
expect(twice.start(status: 200, expected: -1), false, "a second answer on one request is refused")
var called = ArtworkLimits.Intake(limit: 1000)
_ = called.start(status: 200, expected: -1)
_ = called.add(Data([1, 2]))
expect(called.finish(failed: true, cancelled: true), .refused, "a download the caller cancelled halfway is refused, not a failure worth another try")
var calledEarly = ArtworkLimits.Intake(limit: 1000)
expect(calledEarly.finish(failed: true, cancelled: true), .refused, "a download the caller cancelled before any answer is refused, not a failure worth another try")
var busy = ArtworkLimits.Intake(limit: 1000)
_ = busy.start(status: 503, expected: -1)
expect(busy.finish(failed: true, cancelled: true), .failed, "a 503 answer stays worth another try after the download cancels it")
var tooBig = ArtworkLimits.Intake(limit: 4)
_ = tooBig.start(status: 200, expected: -1)
_ = tooBig.add(Data([1, 2, 3, 4, 5]))
expect(tooBig.finish(failed: true, cancelled: true), .refused, "an answer stopped at the limit stays refused after the download cancels it")
var timedOut = ArtworkLimits.Intake(limit: 1000)
_ = timedOut.start(status: 200, expected: -1)
expect(timedOut.finish(failed: true, cancelled: false), .failed, "a download cut off by a network error is still worth another try")

exit(failed ? 1 : 0)
