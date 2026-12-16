import Foundation

struct Biquad: Equatable, Sendable {
    var b0: Double
    var b1: Double
    var b2: Double
    var a1: Double
    var a2: Double

    static let identity = Biquad(b0: 1, b1: 0, b2: 0, a1: 0, a2: 0)

    static func make(_ band: EQBand, sampleRate: Double) -> Biquad {
        let band = band.clamped
        guard band.shapes, sampleRate > 0 else { return .identity }
        let frequency = min(band.frequency, sampleRate * EQLimits.nyquistShare)
        let a = pow(10, band.gain / 40)
        let w = 2 * Double.pi * frequency / sampleRate
        let c = cos(w)
        let alpha = sin(w) / (2 * band.q)
        let r = 2 * a.squareRoot() * alpha
        let b: (Double, Double, Double)
        let d: (Double, Double, Double)
        switch band.kind {
        case .peak:
            b = (1 + alpha * a, -2 * c, 1 - alpha * a)
            d = (1 + alpha / a, -2 * c, 1 - alpha / a)
        case .lowShelf:
            b = (a * ((a + 1) - (a - 1) * c + r), 2 * a * ((a - 1) - (a + 1) * c), a * ((a + 1) - (a - 1) * c - r))
            d = ((a + 1) + (a - 1) * c + r, -2 * ((a - 1) + (a + 1) * c), (a + 1) + (a - 1) * c - r)
        case .highShelf:
            b = (a * ((a + 1) + (a - 1) * c + r), -2 * a * ((a - 1) + (a + 1) * c), a * ((a + 1) + (a - 1) * c - r))
            d = ((a + 1) - (a - 1) * c + r, 2 * ((a - 1) - (a + 1) * c), (a + 1) - (a - 1) * c - r)
        case .lowPass:
            b = ((1 - c) / 2, 1 - c, (1 - c) / 2)
            d = (1 + alpha, -2 * c, 1 - alpha)
        case .highPass:
            b = ((1 + c) / 2, -(1 + c), (1 + c) / 2)
            d = (1 + alpha, -2 * c, 1 - alpha)
        case .notch:
            b = (1, -2 * c, 1)
            d = (1 + alpha, -2 * c, 1 - alpha)
        case .bandPass:
            b = (alpha, 0, -alpha)
            d = (1 + alpha, -2 * c, 1 - alpha)
        }
        return Biquad(b0: b.0 / d.0, b1: b.1 / d.0, b2: b.2 / d.0, a1: d.1 / d.0, a2: d.2 / d.0)
    }

    func decibels(at frequency: Double, sampleRate: Double) -> Double {
        let w = 2 * Double.pi * frequency / sampleRate
        let c1 = cos(w), c2 = cos(2 * w)
        let top = b0 * b0 + b1 * b1 + b2 * b2 + 2 * (b0 * b1 + b1 * b2) * c1 + 2 * b0 * b2 * c2
        let bottom = 1 + a1 * a1 + a2 * a2 + 2 * (a1 + a1 * a2) * c1 + 2 * a2 * c2
        guard top > 0, bottom > 0 else { return -EQResponse.floor }
        return max(10 * log10(top / bottom), -EQResponse.floor)
    }
}
