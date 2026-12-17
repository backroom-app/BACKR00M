import Foundation

enum DemucsLayout {
    static let fftSize = 4096
    static let hop = 1024
    static let bins = 2048
    static let frames = 336
    static let segment = 343_980
    static let pad = hop / 2 * 3
    static let stride = segment * 3 / 4
    static let overlapGain = 1.5
    static let spectrumScale: Float = 128

    static var paddedLength: Int { pad + frames * hop + fftSize - hop }

    static func starts(count: Int) -> [Int] {
        guard count > segment else { return [0] }
        var starts: [Int] = []
        var start = 0
        while start + segment < count {
            starts.append(start)
            start += stride
        }
        starts.append(count - segment)
        return starts
    }

    static func weight(_ index: Int) -> Float {
        let half = segment / 2
        let rise = index < half ? index + 1 : segment - index
        return Float(rise) / Float(half)
    }

    static func reflected(_ index: Int, length: Int) -> Int {
        let inside = index - pad
        if inside < 0 { return -inside }
        if inside >= length { return 2 * length - 2 - inside }
        return inside
    }

    static func window() -> [Float] {
        (0..<fftSize).map { Float(0.5 - 0.5 * cos(2 * Double.pi * Double($0) / Double(fftSize))) }
    }
}
