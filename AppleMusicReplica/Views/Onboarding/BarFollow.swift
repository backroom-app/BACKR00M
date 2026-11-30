import CoreGraphics

struct BarFollow {
    private(set) var shown: CGRect = .null
    private(set) var stillFrames = 0

    mutating func step(live: CGRect, target: CGRect) -> Bool {
        if live != shown {
            shown = live
            stillFrames = 0
            return false
        }
        guard live == target else { return false }
        stillFrames += 1
        return stillFrames >= 1
    }
}
