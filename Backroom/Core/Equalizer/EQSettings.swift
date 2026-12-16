import Foundation

enum EQMode: String, Codable, CaseIterable, Sendable {
    case parametric
    case graphic
}

struct EQSettings: Codable, Equatable, Hashable, Sendable {
    var mode: EQMode
    var bands: [EQBand]
    var graphicGains: [Double]
    var preamp: Double
    var autoHeadroom: Bool
    var limiter: Bool
    var balance: Double

    init(mode: EQMode = .parametric, bands: [EQBand] = [], graphicGains: [Double] = EQGraphic.flat,
         preamp: Double = 0, autoHeadroom: Bool = true, limiter: Bool = true, balance: Double = 0) {
        self.mode = mode
        self.bands = Array(bands.prefix(EQLimits.mostBands))
        self.graphicGains = EQGraphic.fitted(graphicGains)
        self.preamp = EQLimits.clamp(preamp, -EQLimits.mostPreamp, EQLimits.mostPreamp)
        self.autoHeadroom = autoHeadroom
        self.limiter = limiter
        self.balance = EQLimits.clamp(balance, -1, 1)
    }

    static let flat = EQSettings()

    var activeBands: [EQBand] {
        switch mode {
        case .parametric: bands.map(\.clamped).filter(\.shapes)
        case .graphic: EQGraphic.bands(graphicGains).filter(\.shapes)
        }
    }
}

enum EQGraphic {
    static let centers: [Double] = [31, 62, 125, 250, 500, 1000, 2000, 4000, 8000, 16000]
    static let q = 1.41
    static let flat = Array(repeating: 0.0, count: centers.count)

    static func fitted(_ gains: [Double]) -> [Double] {
        (0..<centers.count).map { index in
            index < gains.count ? EQLimits.clamp(gains[index], -EQLimits.mostGain, EQLimits.mostGain) : 0
        }
    }

    static func bands(_ gains: [Double]) -> [EQBand] {
        zip(centers, fitted(gains)).map { EQBand(kind: .peak, frequency: $0, gain: $1, q: q) }
    }

    static func gains(sampledFrom points: [(frequency: Double, gain: Double)]) -> [Double] {
        let sorted = points.filter { $0.frequency > 0 && $0.frequency.isFinite && $0.gain.isFinite }
            .sorted { $0.frequency < $1.frequency }
        guard let first = sorted.first, let last = sorted.last else { return flat }
        return fitted(centers.map { center in
            if center <= first.frequency { return first.gain }
            if center >= last.frequency { return last.gain }
            let upper = sorted.firstIndex { $0.frequency >= center } ?? sorted.count - 1
            let high = sorted[upper], low = sorted[max(upper - 1, 0)]
            guard high.frequency > low.frequency else { return high.gain }
            let share = log(center / low.frequency) / log(high.frequency / low.frequency)
            return low.gain + (high.gain - low.gain) * share
        })
    }
}

enum EQResponse {
    static let floor = 120.0
    static let lowest = 20.0
    static let highest = 20_000.0
    static let curveRate = 48_000.0

    static func frequencies(count: Int) -> [Double] {
        guard count > 1 else { return [lowest] }
        let span = log(highest / lowest)
        return (0..<count).map { lowest * exp(span * Double($0) / Double(count - 1)) }
    }

    static func decibels(_ bands: [EQBand], at frequency: Double, sampleRate: Double = curveRate) -> Double {
        bands.reduce(0) { $0 + Biquad.make($1, sampleRate: sampleRate).decibels(at: frequency, sampleRate: sampleRate) }
    }

    static func curve(_ bands: [EQBand], count: Int, sampleRate: Double = curveRate) -> [Double] {
        let filters = bands.map { Biquad.make($0, sampleRate: sampleRate) }
        return frequencies(count: count).map { frequency in
            filters.reduce(0) { $0 + $1.decibels(at: frequency, sampleRate: sampleRate) }
        }
    }

    static func mostBoost(_ bands: [EQBand], sampleRate: Double = curveRate) -> Double {
        curve(bands, count: 512, sampleRate: sampleRate).max() ?? 0
    }
}

struct EQHeadroom: Equatable, Sendable {
    let mostBoost: Double
    let preamp: Double

    init(_ settings: EQSettings, sampleRate: Double = EQResponse.curveRate) {
        let boost = EQResponse.mostBoost(settings.activeBands, sampleRate: sampleRate)
        mostBoost = boost
        let peak = boost + settings.preamp
        preamp = settings.autoHeadroom && peak > 0 ? settings.preamp - peak : settings.preamp
    }

    var left: Double { -(mostBoost + preamp) }
    var mayClip: Bool { left < -EQLimits.flatGain }
}
