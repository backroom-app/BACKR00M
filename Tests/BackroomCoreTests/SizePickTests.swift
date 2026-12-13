import Testing
@testable import BackroomCore

struct SizePickTests {
    @Test func largestHeldSizeIsPicked() {
        let pick = SizePick.largest([192, 1400, 768], has: { _ in true })
        #expect(pick == SizePick(size: 1400, gone: []), "the largest listed size is picked when it is held")
    }

    @Test func aMissingLargestFallsThroughToTheNextSize() {
        let pick = SizePick.largest([192, 1400, 768], has: { $0 != 1400 })
        #expect(pick.size == 768, "a size the index lists but the cache no longer has is a miss: the next size down is tried")
        #expect(pick.gone == [1400], "the missing size is named so the index drops it")
    }

    @Test func nothingHeldPicksNothingAndDropsEverySize() {
        let pick = SizePick.largest([192, 768], has: { _ in false })
        #expect(pick.size == nil, "no held size, no pick")
        #expect(pick.gone == [768, 192], "every listed size that was tried and missing is named")
        #expect(SizePick.largest([], has: { _ in true }) == SizePick(size: nil, gone: []), "an empty index picks nothing")
    }

    @Test func reusableSizeIsTheSmallestHeldCopyWithinReach() {
        let pick = SizePick.first([192, 768, 1400], next: { ArtworkLimits.reusableSize($0, for: 384) }, has: { _ in true })
        #expect(pick == SizePick(size: 768, gone: []), "the smallest held copy at least the size asked, at most twice it, is reused")
        #expect(SizePick.first([192, 1400], next: { ArtworkLimits.reusableSize($0, for: 384) }, has: { _ in true }).size == nil,
                "a copy too small or more than twice the size asked is not reused")
    }

    @Test func aMissingReusableSizeFallsThroughToTheNextReusableOne() {
        let pick = SizePick.first([384, 512, 768, 1400], next: { ArtworkLimits.reusableSize($0, for: 384) }, has: { $0 != 384 })
        #expect(pick.size == 512, "a reusable size missing from the cache falls through to the next reusable size up")
        #expect(pick.gone == [384], "the missing size is named so the index drops it")
        let none = SizePick.first([384, 1400], next: { ArtworkLimits.reusableSize($0, for: 384) }, has: { $0 != 384 })
        #expect(none == SizePick(size: nil, gone: [384]), "a size past reach is never tried, so never dropped")
    }

    @Test func eachSizeIsAskedAtMostOnceAndStopsAtTheFirstHeld() {
        var asked: [Int] = []
        let pick = SizePick.largest([192, 384, 768, 1400], has: { asked.append($0); return $0 == 768 })
        #expect(pick.size == 768)
        #expect(asked == [1400, 768], "sizes are tried largest first and the walk stops at the first held one")
    }
}
