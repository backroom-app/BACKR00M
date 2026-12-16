import Foundation

enum EQCurveScale {
    static let shownGain = 18.0

    static func x(_ frequency: Double) -> Double {
        let f = EQLimits.clamp(frequency, EQResponse.lowest, EQResponse.highest)
        return log(f / EQResponse.lowest) / log(EQResponse.highest / EQResponse.lowest)
    }

    static func frequency(x: Double) -> Double {
        let share = EQLimits.clamp(x, 0, 1)
        return EQResponse.lowest * pow(EQResponse.highest / EQResponse.lowest, share)
    }

    static func y(_ gain: Double) -> Double {
        (shownGain - EQLimits.clamp(gain, -shownGain, shownGain)) / (2 * shownGain)
    }

    static func gain(y: Double) -> Double {
        shownGain - 2 * shownGain * EQLimits.clamp(y, 0, 1)
    }

    static func dragged(_ band: EQBand, toX x: Double, y: Double) -> EQBand {
        var next = band
        next.frequency = (frequency(x: x) * 10).rounded() / 10
        if band.kind.hasGain { next.gain = (gain(y: y) * 10).rounded() / 10 }
        return next.clamped
    }

    static func pinched(_ band: EQBand, by scale: Double) -> EQBand {
        guard scale.isFinite, scale > 0 else { return band }
        var next = band
        next.q = (band.q / scale * 100).rounded() / 100
        return next.clamped
    }

    static func newBandFrequency(among bands: [EQBand]) -> Double {
        let marks = ([0.0, 1.0] + bands.map { x($0.frequency) }).sorted()
        var best = (gap: 0.0, middle: 0.5)
        for (low, high) in zip(marks, marks.dropFirst()) where high - low > best.gap {
            best = (high - low, (low + high) / 2)
        }
        return (frequency(x: best.middle)).rounded()
    }
}

enum EQText {
    static func frequency(_ hertz: Double) -> String {
        if hertz >= 1000 {
            let k = hertz / 1000
            let rounded = (k * 10).rounded() / 10
            return rounded == rounded.rounded() ? "\(Int(rounded)) kHz" : String(format: "%.1f kHz", rounded)
        }
        return "\(Int(hertz.rounded())) Hz"
    }

    static func shortFrequency(_ hertz: Double) -> String {
        hertz >= 1000 ? frequency(hertz).replacingOccurrences(of: " kHz", with: "k") : "\(Int(hertz.rounded()))"
    }

    static func gain(_ decibels: Double) -> String {
        let rounded = (decibels * 10).rounded() / 10
        guard rounded != 0 else { return "0.0 dB" }
        return String(format: "%+.1f dB", rounded)
    }

    static func q(_ value: Double) -> String {
        String(format: "Q %.2f", value)
    }

    static func headroom(_ room: EQHeadroom) -> String {
        room.mayClip ? "May clip by \(String(format: "%.1f", -room.left)) dB" : "Headroom \(String(format: "%.1f", max(room.left, 0))) dB"
    }

    static func kind(_ kind: EQFilterKind) -> String {
        switch kind {
        case .peak: "Peak"
        case .lowShelf: "Low Shelf"
        case .highShelf: "High Shelf"
        case .lowPass: "Low Pass"
        case .highPass: "High Pass"
        case .notch: "Notch"
        case .bandPass: "Band Pass"
        }
    }
}
