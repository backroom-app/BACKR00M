import Foundation

struct SizePick: Equatable, Sendable {
    let size: Int?
    let gone: [Int]

    static func largest(_ sizes: some Sequence<Int>, has: (Int) -> Bool) -> SizePick {
        first(sizes, next: { $0.max() }, has: has)
    }

    static func first(_ sizes: some Sequence<Int>, next: (Set<Int>) -> Int?, has: (Int) -> Bool) -> SizePick {
        var left = Set(sizes)
        var gone: [Int] = []
        while let size = next(left) {
            if has(size) { return SizePick(size: size, gone: gone) }
            gone.append(size)
            left.remove(size)
        }
        return SizePick(size: nil, gone: gone)
    }
}
