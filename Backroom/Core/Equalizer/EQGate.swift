import Foundation

enum EQGate {
    static func unlocked(debug: Bool, pass: () -> Bool) -> Bool {
        LanternAsk.allows(debug: debug, unlocked: pass)
    }

    static func plays(_ state: EQState, unlocked: Bool) -> Bool {
        state.on && unlocked
    }

    static func changed(_ state: EQState, unlocked: Bool, _ change: (inout EQState) -> Void) -> EQState? {
        guard unlocked else { return nil }
        var next = state
        change(&next)
        return next
    }

    static func asks(unlocked: Bool) -> Bool {
        LanternAsk.shows(.feature(.equalizer), unlocked: unlocked, askedAfterSignUp: true)
    }
}

enum EQKnob: CaseIterable, Sendable {
    case frequency
    case gain
    case q
}

enum EQSlider {
    static func position(_ band: EQBand, _ knob: EQKnob) -> Double {
        switch knob {
        case .frequency:
            return EQCurveScale.x(band.frequency)
        case .gain:
            return (EQLimits.clamp(band.gain, -EQLimits.mostGain, EQLimits.mostGain) + EQLimits.mostGain) / (2 * EQLimits.mostGain)
        case .q:
            let q = EQLimits.clamp(band.q, EQLimits.lowestQ, EQLimits.highestQ)
            return log(q / EQLimits.lowestQ) / log(EQLimits.highestQ / EQLimits.lowestQ)
        }
    }

    static func moved(_ band: EQBand, _ knob: EQKnob, to position: Double) -> EQBand {
        let share = EQLimits.clamp(position, 0, 1)
        var next = band
        switch knob {
        case .frequency:
            next.frequency = (EQCurveScale.frequency(x: share) * 10).rounded() / 10
        case .gain:
            guard band.kind.hasGain else { return band }
            next.gain = ((share * 2 - 1) * EQLimits.mostGain * 10).rounded() / 10
        case .q:
            next.q = (EQLimits.lowestQ * pow(EQLimits.highestQ / EQLimits.lowestQ, share) * 100).rounded() / 100
        }
        return next.clamped
    }

    static func typed(_ band: EQBand, _ knob: EQKnob, _ text: String) -> EQBand? {
        var words = text.lowercased().replacingOccurrences(of: " ", with: "").replacingOccurrences(of: ",", with: ".")
        var scale = 1.0
        switch knob {
        case .frequency:
            if words.hasSuffix("khz") { words.removeLast(3); scale = 1000 }
            else if words.hasSuffix("hz") { words.removeLast(2) }
            else if words.hasSuffix("k") { words.removeLast(); scale = 1000 }
        case .gain:
            if words.hasSuffix("db") { words.removeLast(2) }
        case .q:
            if words.hasPrefix("q") { words.removeFirst() }
        }
        guard let value = Double(words), value.isFinite else { return nil }
        var next = band
        switch knob {
        case .frequency: next.frequency = value * scale
        case .gain:
            guard band.kind.hasGain else { return nil }
            next.gain = value
        case .q: next.q = value
        }
        return next.clamped
    }
}
