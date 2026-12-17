import Foundation

struct EQPreset: Codable, Equatable, Hashable, Identifiable, Sendable {
    var id: String
    var name: String
    var settings: EQSettings
}

enum EQPresetText {
    struct Read: Equatable, Sendable {
        var settings: EQSettings
        var skipped: Int
        var cut: Int
    }

    static func read(_ text: String) -> Read? {
        var preamp: Double?
        var bands: [EQBand] = []
        var graphic: [(frequency: Double, gain: Double)] = []
        var skipped = 0
        for raw in text.split(whereSeparator: \.isNewline) {
            let line = raw.split(separator: "#", maxSplits: 1, omittingEmptySubsequences: false).first.map(String.init) ?? ""
            let words = line.split(whereSeparator: { $0 == " " || $0 == "\t" }).map(String.init)
            guard let head = words.first?.lowercased() else { continue }
            if head == "preamp:", words.count >= 2, let value = number(words[1]) {
                preamp = (preamp ?? 0) + value
            } else if head.hasPrefix("filter") {
                if let band = band(words) { bands.append(band) } else { skipped += 1 }
            } else if head == "graphiceq:" {
                graphic += graphicPoints(line)
            }
        }
        if bands.isEmpty, !graphic.isEmpty {
            return Read(settings: EQSettings(mode: .graphic, graphicGains: EQGraphic.gains(sampledFrom: graphic),
                                             preamp: preamp ?? 0),
                        skipped: skipped, cut: 0)
        }
        guard !bands.isEmpty || preamp != nil else { return nil }
        let cut = max(0, bands.count - EQLimits.mostBands)
        return Read(settings: EQSettings(mode: .parametric, bands: bands, preamp: preamp ?? 0),
                    skipped: skipped, cut: cut)
    }

    static func written(_ settings: EQSettings) -> String {
        let bands = settings.mode == .graphic ? EQGraphic.bands(settings.graphicGains) : settings.bands
        var lines = ["Preamp: \(decimal(settings.preamp, places: 1)) dB"]
        for (index, raw) in bands.enumerated() {
            let band = raw.clamped
            var line = "Filter \(index + 1): \(band.on ? "ON" : "OFF") \(code(band.kind)) Fc \(decimal(band.frequency, places: band.frequency.rounded() == band.frequency ? 0 : 1)) Hz"
            if band.kind.hasGain { line += " Gain \(decimal(band.gain, places: 1)) dB" }
            line += " Q \(decimal(band.q, places: 2))"
            lines.append(line)
        }
        return lines.joined(separator: "\n") + "\n"
    }

    private static func band(_ words: [String]) -> EQBand? {
        let lower = words.map { $0.lowercased() }
        guard let switchIndex = lower.firstIndex(where: { $0 == "on" || $0 == "off" }),
              switchIndex + 1 < lower.count,
              let kind = kind(lower[switchIndex + 1]) else { return nil }
        let rest = Array(lower[(switchIndex + 2)...])
        guard let frequency = value(after: "fc", in: rest), frequency > 0 else { return nil }
        let gain = value(after: "gain", in: rest) ?? 0
        let q: Double
        if let given = value(after: "q", in: rest), given > 0 {
            q = given
        } else if let octaves = value(after: "oct", in: rest) ?? value(after: "bw", in: rest), octaves > 0 {
            let spread = pow(2, octaves)
            q = spread.squareRoot() / (spread - 1)
        } else {
            q = EQLimits.defaultQ
        }
        return EQBand(kind: kind, frequency: frequency, gain: gain, q: q, on: lower[switchIndex] == "on").clamped
    }

    private static func kind(_ code: String) -> EQFilterKind? {
        switch code {
        case "pk", "peq", "pkn": .peak
        case "ls", "lsc", "lsq", "lowshelf": .lowShelf
        case "hs", "hsc", "hsq", "highshelf": .highShelf
        case "lp", "lpq": .lowPass
        case "hp", "hpq": .highPass
        case "no", "notch": .notch
        case "bp", "bandpass": .bandPass
        default: nil
        }
    }

    private static func code(_ kind: EQFilterKind) -> String {
        switch kind {
        case .peak: "PK"
        case .lowShelf: "LSC"
        case .highShelf: "HSC"
        case .lowPass: "LPQ"
        case .highPass: "HPQ"
        case .notch: "NO"
        case .bandPass: "BP"
        }
    }

    private static func value(after key: String, in words: [String]) -> Double? {
        guard let index = words.firstIndex(of: key), index + 1 < words.count else { return nil }
        return number(words[index + 1])
    }

    private static func number(_ text: String) -> Double? {
        let trimmed = text.trimmingCharacters(in: CharacterSet(charactersIn: ";,"))
        guard let value = Double(trimmed), value.isFinite else { return nil }
        return value
    }

    private static func graphicPoints(_ line: String) -> [(frequency: Double, gain: Double)] {
        guard let colon = line.firstIndex(of: ":") else { return [] }
        return line[line.index(after: colon)...].split(separator: ";").compactMap { pair in
            let parts = pair.split(whereSeparator: { $0 == " " || $0 == "\t" }).compactMap { Double($0) }
            guard parts.count == 2, parts[0].isFinite, parts[1].isFinite else { return nil }
            return (parts[0], parts[1])
        }
    }

    private static func decimal(_ value: Double, places: Int) -> String {
        let scale = pow(10, Double(places))
        let rounded = (value * scale).rounded() / scale
        let shown = rounded == 0 ? 0 : rounded
        return String(format: "%.\(places)f", shown)
    }
}
