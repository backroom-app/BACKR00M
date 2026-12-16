import Foundation

enum EQPresets {
    static let flatID = "builtin.flat"

    static let builtIn: [EQPreset] = [
        EQPreset(id: flatID, name: "Flat", settings: .flat),
        graphic("builtin.bass", "Bass Boost", [6, 5, 4, 2, 0, 0, 0, 0, 0, 0]),
        graphic("builtin.bass-cut", "Bass Cut", [-6, -5, -4, -2, 0, 0, 0, 0, 0, 0]),
        graphic("builtin.treble", "Treble Boost", [0, 0, 0, 0, 0, 0, 1, 3, 4, 5]),
        graphic("builtin.vocal", "Vocal", [-2, -2, -1, 0, 2, 3, 3, 2, 0, -1]),
        graphic("builtin.loudness", "Loudness", [5, 4, 2, 0, -1, 0, 0, 1, 3, 4]),
        graphic("builtin.late-night", "Late Night", [-4, -3, -1, 0, 1, 2, 2, 1, -1, -3]),
        graphic("builtin.acoustic", "Acoustic", [3, 3, 2, 1, 1, 1, 2, 2, 2, 1]),
        graphic("builtin.electronic", "Electronic", [4, 4, 1, 0, -2, 1, 0, 1, 4, 5]),
        EQPreset(id: "builtin.harman", name: "Warm Tilt", settings: EQSettings(mode: .parametric, bands: [
            EQBand(kind: .lowShelf, frequency: 105, gain: 4, q: 0.71),
            EQBand(kind: .highShelf, frequency: 6000, gain: -2, q: 0.71),
        ])),
    ]

    static func isBuiltIn(_ id: String) -> Bool {
        builtIn.contains { $0.id == id }
    }

    private static func graphic(_ id: String, _ name: String, _ gains: [Double]) -> EQPreset {
        EQPreset(id: id, name: name, settings: EQSettings(mode: .graphic, graphicGains: gains))
    }
}

struct EQOutput: Codable, Equatable, Hashable, Sendable {
    var uid: String
    var name: String
}

struct EQOutputRule: Codable, Equatable, Hashable, Sendable {
    var output: EQOutput
    var presetID: String
}

enum EQOutputPick {
    static func preset(for output: EQOutput?, rules: [EQOutputRule], fallback: String) -> String {
        guard let output else { return fallback }
        if let byID = rules.last(where: { !output.uid.isEmpty && $0.output.uid == output.uid }) {
            return byID.presetID
        }
        let name = output.name.trimmingCharacters(in: .whitespaces).lowercased()
        if !name.isEmpty, let byName = rules.last(where: { $0.output.name.trimmingCharacters(in: .whitespaces).lowercased() == name }) {
            return byName.presetID
        }
        return fallback
    }

    static func setting(_ output: EQOutput, to presetID: String?, in rules: [EQOutputRule]) -> [EQOutputRule] {
        var kept = rules.filter { !same($0.output, output) }
        if let presetID { kept.append(EQOutputRule(output: output, presetID: presetID)) }
        return kept
    }

    private static func same(_ a: EQOutput, _ b: EQOutput) -> Bool {
        a.uid.isEmpty || b.uid.isEmpty ? a.name == b.name : a.uid == b.uid
    }
}
