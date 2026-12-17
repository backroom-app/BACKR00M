import Foundation
import Testing
@testable import BackroomCore

struct CleanPrintTests {
    private struct Noise {
        var state: UInt64
        mutating func next() -> Double {
            state = state &* 6364136223846793005 &+ 1442695040888963407
            return Double(state >> 11) / Double(1 << 53)
        }
    }

    private static func song(seconds: Double, seed: UInt64, gain: Double = 0) -> CleanPrint {
        var noise = Noise(state: seed)
        let frames = Int(seconds / CleanPrint.envelopeSeconds)
        var level = -20.0
        var envelope: [UInt8] = []
        for _ in 0..<frames {
            level = max(-45, min(-4, level + (noise.next() - 0.5) * 6))
            envelope.append(CleanPrint.level(level + gain))
        }
        let bandFrames = Int(seconds / CleanPrint.bandSeconds)
        var bands: [UInt8] = []
        for _ in 0..<(bandFrames * CleanPrint.bandCount) {
            bands.append(CleanPrint.level(-50 + noise.next() * 40 + gain))
        }
        return CleanPrint(length: seconds, envelope: envelope, bands: bands)
    }

    private static func delayed(_ source: CleanPrint, by seconds: Double) -> CleanPrint {
        let silent = CleanPrint.level(CleanPrint.floorDB)
        let envelope = [UInt8](repeating: silent, count: Int((seconds / CleanPrint.envelopeSeconds).rounded())) + source.envelope
        let bands = [UInt8](repeating: silent, count: Int((seconds / CleanPrint.bandSeconds).rounded()) * CleanPrint.bandCount) + source.bands
        return CleanPrint(length: source.length + seconds, envelope: envelope, bands: bands)
    }

    @Test func printsMatchTheSameRecording() {
        let original = Self.song(seconds: 30, seed: 7)
        let decoded = CleanPrint(encoded: original.encoded)
        #expect(decoded == original, "a print survives encoding")
        #expect(CleanPrint(encoded: "bm9wZQ==") == nil, "a broken print is refused")

        let same = CleanPrintCompare.compare(original, original)
        #expect(same.isSame && same.offset == 0, "a print matches itself")

        let later = Self.delayed(original, by: 1.5)
        let shifted = CleanPrintCompare.compare(later, original)
        #expect(shifted.isSame, "a copy with 1.5 s of silence first is the same recording (\(shifted))")
        #expect(abs(shifted.offset - 1.5) < 0.011, "the offset is measured (\(shifted.offset))")

        let louder = CleanPrintCompare.compare(Self.song(seconds: 30, seed: 7, gain: 3), original)
        #expect(louder.isSame, "a louder master of the same recording still matches (\(louder))")

        let other = CleanPrintCompare.compare(Self.song(seconds: 30, seed: 99), original)
        #expect(!other.isSame, "a different recording does not match (\(other))")

        var longer = original
        longer.length += 0.5
        #expect(!CleanPrintCompare.compare(longer, original).isSame, "a copy 0.5 s longer with no offset does not match")
    }

    @Test func theLongestSongsPrintFitsTheServer() {
        let seconds = 30.0 * 60
        let envelope = [UInt8](repeating: 0, count: Int(seconds / CleanPrint.envelopeSeconds))
        let bands = [UInt8](repeating: 0, count: Int(seconds / CleanPrint.bandSeconds) * CleanPrint.bandCount)
        let print = CleanPrint(length: seconds, envelope: envelope, bands: bands)
        #expect(print.encoded.count <= 625_000, "a 30-minute song's print fits clean_maps.print (migration 20261215220100), \(print.encoded.count) characters")
    }
}
