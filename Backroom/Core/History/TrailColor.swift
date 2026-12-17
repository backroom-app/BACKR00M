import Foundation

struct TrailRGB: Equatable, Sendable {
    let red: Double
    let green: Double
    let blue: Double
}

enum TrailColor {
    static let lightness = 0.5...0.66
    static let leastSaturation = 0.55
    static let grayBelow = 0.08

    static func of(average: TrailRGB?, key: String) -> TrailRGB {
        let named = (hue: steadyHue(key), saturation: 0.7, lightness: 0.58)
        guard let average else { return rgb(named) }
        let found = hsl(average)
        guard found.chroma >= grayBelow else { return rgb(named) }
        return rgb((found.hue,
                    max(found.saturation, leastSaturation),
                    min(max(found.lightness, lightness.lowerBound), lightness.upperBound)))
    }

    static func steadyHue(_ key: String) -> Double {
        var hash: UInt64 = 0xcbf2_9ce4_8422_2325
        for byte in key.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil).utf8 {
            hash ^= UInt64(byte)
            hash = hash &* 0x0000_0100_0000_01b3
        }
        return Double(hash % 360)
    }

    private static func hsl(_ color: TrailRGB) -> (hue: Double, saturation: Double, lightness: Double, chroma: Double) {
        let red = min(max(color.red, 0), 1)
        let green = min(max(color.green, 0), 1)
        let blue = min(max(color.blue, 0), 1)
        let high = max(red, green, blue)
        let low = min(red, green, blue)
        let chroma = high - low
        let lightness = (high + low) / 2
        guard chroma > 0 else { return (0, 0, lightness, 0) }
        let saturation = chroma / (1 - abs(2 * lightness - 1))
        let sector: Double
        if high == red {
            sector = ((green - blue) / chroma).truncatingRemainder(dividingBy: 6)
        } else if high == green {
            sector = (blue - red) / chroma + 2
        } else {
            sector = (red - green) / chroma + 4
        }
        return ((sector * 60 + 360).truncatingRemainder(dividingBy: 360), min(saturation, 1), lightness, chroma)
    }

    private static func rgb(_ color: (hue: Double, saturation: Double, lightness: Double)) -> TrailRGB {
        let chroma = (1 - abs(2 * color.lightness - 1)) * color.saturation
        let sector = color.hue / 60
        let x = chroma * (1 - abs(sector.truncatingRemainder(dividingBy: 2) - 1))
        let (r, g, b): (Double, Double, Double)
        switch sector {
        case ..<1: (r, g, b) = (chroma, x, 0)
        case ..<2: (r, g, b) = (x, chroma, 0)
        case ..<3: (r, g, b) = (0, chroma, x)
        case ..<4: (r, g, b) = (0, x, chroma)
        case ..<5: (r, g, b) = (x, 0, chroma)
        default: (r, g, b) = (chroma, 0, x)
        }
        let m = color.lightness - chroma / 2
        return TrailRGB(red: r + m, green: g + m, blue: b + m)
    }
}
