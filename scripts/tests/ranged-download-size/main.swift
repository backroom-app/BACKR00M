import Foundation

var failed = false
@MainActor func expect<T: Equatable>(_ actual: T, _ expected: T, _ what: String) {
    if actual != expected { print("FAIL \(what): got \(actual), expected \(expected)"); failed = true }
}

let gb: Int64 = 1024 * 1024 * 1024
let most = 4 * gb

expect(RangeTotal.verdict(5_000_000, most: most, free: nil), .fits, "a 5 MB song downloads when the free space can't be read")
expect(RangeTotal.verdict(5_000_000, most: most, free: 10 * gb), .fits, "a 5 MB song downloads with room to spare")
expect(RangeTotal.verdict(most, most: most, free: nil), .fits, "a song of exactly the byte limit downloads")
expect(RangeTotal.verdict(most + 1, most: most, free: nil), .tooBig, "a song one byte over the byte limit is refused")
expect(RangeTotal.verdict(most + 1, most: most, free: 10 * gb), .tooBig, "a song over the byte limit is refused even with room for it")
expect(RangeTotal.verdict(Int64.max, most: most, free: 10 * gb), .tooBig, "a server claiming an endless file is refused")
expect(RangeTotal.verdict(2 * gb, most: most, free: gb), .noRoom, "a song bigger than the free space is refused as out of space")
expect(RangeTotal.verdict(gb, most: most, free: gb), .fits, "a song of exactly the free space downloads")
expect(RangeTotal.verdict(gb + 1, most: most, free: gb), .noRoom, "a song one byte over the free space is refused as out of space")
expect(RangeTotal.verdict(5 * gb, most: most, free: gb), .noRoom, "a song over both limits on a full phone is refused as out of space, like other song downloads")
expect(RangeTotal.verdict(10, most: most, free: 0), .noRoom, "any song is refused as out of space on a full phone")
expect(RangeTotal.verdict(1, most: most, free: 1), .fits, "a one-byte song fits one free byte")

exit(failed ? 1 : 0)
