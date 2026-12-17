import Foundation

struct EQState: Codable, Equatable, Sendable {
    var on = false
    var settings = EQSettings.flat
    var presetID: String? = EQPresets.flatID
    var userPresets: [EQPreset] = []
    var outputRules: [EQOutputRule] = []
    var followsOutput = true
    var homePresetID: String? = EQPresets.flatID
    var fromRule = false

    init() {}

    private enum Keys: String, CodingKey {
        case on, settings, presetID, userPresets, outputRules, followsOutput, homePresetID, fromRule
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: Keys.self)
        on = (try? c.decodeIfPresent(Bool.self, forKey: .on)) ?? false
        settings = (try? c.decodeIfPresent(EQSettings.self, forKey: .settings)) ?? .flat
        presetID = try? c.decodeIfPresent(String.self, forKey: .presetID)
        userPresets = (try? c.decodeIfPresent([EQPreset].self, forKey: .userPresets)) ?? []
        outputRules = (try? c.decodeIfPresent([EQOutputRule].self, forKey: .outputRules)) ?? []
        followsOutput = (try? c.decodeIfPresent(Bool.self, forKey: .followsOutput)) ?? true
        homePresetID = try? c.decodeIfPresent(String.self, forKey: .homePresetID)
        fromRule = (try? c.decodeIfPresent(Bool.self, forKey: .fromRule)) ?? false
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: Keys.self)
        try c.encode(on, forKey: .on)
        try c.encode(settings, forKey: .settings)
        try c.encodeIfPresent(presetID, forKey: .presetID)
        try c.encode(userPresets, forKey: .userPresets)
        try c.encode(outputRules, forKey: .outputRules)
        try c.encode(followsOutput, forKey: .followsOutput)
        try c.encodeIfPresent(homePresetID, forKey: .homePresetID)
        try c.encode(fromRule, forKey: .fromRule)
    }

    var presets: [EQPreset] { EQPresets.builtIn + userPresets }

    func preset(_ id: String?) -> EQPreset? {
        guard let id else { return nil }
        return presets.first { $0.id == id }
    }

    var presetName: String {
        preset(presetID)?.name ?? "Custom"
    }

    mutating func choose(_ id: String) {
        guard let picked = preset(id) else { return }
        settings = picked.settings
        presetID = id
        homePresetID = id
        fromRule = false
    }

    mutating func edit(_ next: EQSettings) {
        guard next != settings else { return }
        settings = next
        if preset(presetID)?.settings != next { presetID = nil }
    }

    @discardableResult
    mutating func saveAs(_ name: String, id: String) -> EQPreset? {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !EQPresets.isBuiltIn(id) else { return nil }
        let made = EQPreset(id: id, name: trimmed, settings: settings)
        if let index = userPresets.firstIndex(where: { $0.id == id }) {
            userPresets[index] = made
        } else {
            userPresets.append(made)
        }
        presetID = id
        homePresetID = id
        return made
    }

    mutating func delete(_ id: String) {
        guard !EQPresets.isBuiltIn(id) else { return }
        userPresets.removeAll { $0.id == id }
        outputRules.removeAll { $0.presetID == id }
        if presetID == id { presetID = nil }
        if homePresetID == id { homePresetID = EQPresets.flatID }
    }

    mutating func rename(_ id: String, to name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let index = userPresets.firstIndex(where: { $0.id == id }) else { return }
        userPresets[index].name = trimmed
    }

    mutating func assign(_ output: EQOutput, to id: String?) {
        outputRules = EQOutputPick.setting(output, to: id, in: outputRules)
    }

    func rule(for output: EQOutput) -> String? {
        let picked = EQOutputPick.preset(for: output, rules: outputRules, fallback: "")
        return picked.isEmpty ? nil : picked
    }

    mutating func moved(to output: EQOutput?) {
        guard followsOutput else { return }
        if let output, let ruled = rule(for: output), let picked = preset(ruled) {
            if presetID != ruled || !fromRule {
                settings = picked.settings
                presetID = ruled
            }
            fromRule = true
        } else if fromRule {
            fromRule = false
            let home = preset(homePresetID) ?? EQPresets.builtIn[0]
            settings = home.settings
            presetID = home.id
        }
    }
}
