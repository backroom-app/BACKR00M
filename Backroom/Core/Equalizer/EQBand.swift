import Foundation

enum EQFilterKind: String, Codable, CaseIterable, Sendable {
    case peak
    case lowShelf
    case highShelf
    case lowPass
    case highPass
    case notch
    case bandPass

    var hasGain: Bool {
        switch self {
        case .peak, .lowShelf, .highShelf: true
        case .lowPass, .highPass, .notch, .bandPass: false
        }
    }
}

struct EQBand: Codable, Equatable, Hashable, Sendable {
    var kind: EQFilterKind
    var frequency: Double
    var gain: Double
    var q: Double
    var on: Bool

    init(kind: EQFilterKind = .peak, frequency: Double, gain: Double = 0, q: Double = EQLimits.defaultQ, on: Bool = true) {
        self.kind = kind
        self.frequency = frequency
        self.gain = gain
        self.q = q
        self.on = on
    }

    var clamped: EQBand {
        EQBand(kind: kind,
               frequency: EQLimits.clamp(frequency, EQLimits.lowestFrequency, EQLimits.highestFrequency),
               gain: EQLimits.clamp(gain, -EQLimits.mostGain, EQLimits.mostGain),
               q: EQLimits.clamp(q, EQLimits.lowestQ, EQLimits.highestQ),
               on: on)
    }

    var shapes: Bool {
        on && (kind.hasGain ? abs(gain) >= EQLimits.flatGain : true)
    }
}

enum EQLimits {
    static let mostBands = 16
    static let lowestFrequency = 10.0
    static let highestFrequency = 22_000.0
    static let mostGain = 24.0
    static let mostPreamp = 24.0
    static let lowestQ = 0.1
    static let highestQ = 24.0
    static let defaultQ = 0.7071
    static let flatGain = 0.005
    static let nyquistShare = 0.49

    static func clamp(_ value: Double, _ low: Double, _ high: Double) -> Double {
        guard value.isFinite else { return low }
        return min(max(value, low), high)
    }
}
