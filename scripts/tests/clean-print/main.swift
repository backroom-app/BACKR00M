import Foundation
var failures = 0
func check(_ ok: Bool, _ name: String) {
    if !ok { print("FAIL \(name)"); failures += 1 }
}
struct Noise {
    var state: UInt64
    mutating func next() -> Double {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return Double(state >> 11) / Double(1 << 53)
    }
}
func song(seconds: Double, seed: UInt64, gain: Double = 0) -> CleanPrint {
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
func delayed(_ print: CleanPrint, by seconds: Double) -> CleanPrint {
    let silent = CleanPrint.level(CleanPrint.floorDB)
    let envelope = [UInt8](repeating: silent, count: Int((seconds / CleanPrint.envelopeSeconds).rounded())) + print.envelope
    let bands = [UInt8](repeating: silent, count: Int((seconds / CleanPrint.bandSeconds).rounded()) * CleanPrint.bandCount) + print.bands
    return CleanPrint(length: print.length + seconds, envelope: envelope, bands: bands)
}

let original = song(seconds: 30, seed: 7)
let decoded = CleanPrint(encoded: original.encoded)
check(decoded == original, "a print survives encoding")
check(CleanPrint(encoded: "bm9wZQ==") == nil, "a broken print is refused")

let same = CleanPrintCompare.compare(original, original)
check(same.isSame && same.offset == 0, "a print matches itself")

let later = delayed(original, by: 1.5)
let shifted = CleanPrintCompare.compare(later, original)
check(shifted.isSame, "a copy with 1.5 s of silence first is the same recording (\(shifted))")
check(abs(shifted.offset - 1.5) < 0.011, "the offset is measured (\(shifted.offset))")

let louder = CleanPrintCompare.compare(song(seconds: 30, seed: 7, gain: 3), original)
check(louder.isSame, "a louder master of the same recording still matches (\(louder))")

let other = CleanPrintCompare.compare(song(seconds: 30, seed: 99), original)
check(!other.isSame, "a different recording does not match (\(other))")

var longer = original
longer.length += 0.5
check(!CleanPrintCompare.compare(longer, original).isSame, "a copy 0.5 s longer with no offset does not match")

if failures > 0 { exit(1) }
print("clean-print: ok")
