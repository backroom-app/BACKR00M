import Foundation
import Testing
@testable import BackroomCore

struct ModuleSettingsTests {
    private let here = ModuleOrigin.hex([UInt8](repeating: 0x11, count: 32))
    private let there = ModuleOrigin.hex([UInt8](repeating: 0x22, count: 32))

    private func saved(_ moduleID: String, _ key: String, from origin: String? = nil) -> String {
        ModuleOrigin.setting(key, in: ModuleOrigin.settings(moduleID: moduleID, origin: origin ?? here))
    }

    @Test func settings() {
        #expect(saved("com.example.src", "token") != saved("com.example", "src.token"),
                "a module whose id is a dotted start of another's can't read that module's setting")
        #expect(saved("ytm", "auth.token") != saved("ytm.auth", "token"),
                "a dotted setting key can't be read by a module with a longer id")
        #expect(saved("victim", "token", from: here) != saved("victim", "token", from: there),
                "a module from another address with the same id can't read the first one's settings")
        #expect(saved("a", "token") == saved("a", "token"), "a module reads back what it saved")

        let tricky = ["a.b", "a/b", "a@b", "a b", "ä", "", "=="]
        let encoded = tricky.map { ModuleOrigin.setting($0, in: "") }
        #expect(Set(encoded).count == tricky.count, "every setting key gets its own name")
        #expect(encoded.allSatisfy { $0.unicodeScalars.allSatisfy { CharacterSet.alphanumerics.contains($0) && $0.isASCII || "-_".unicodeScalars.contains($0) } },
                "setting keys are written with letters, digits, - and _ only")

        let every = ModuleOrigin.everySetting(moduleID: "a")
        #expect(saved("a", "k", from: here).hasPrefix(every) && saved("a", "k", from: there).hasPrefix(every),
                "removing a module reaches its settings from every address")
        #expect(!saved("a.b", "k").hasPrefix(every) && !saved("a-b", "k").hasPrefix(every),
                "removing a module leaves modules with longer ids alone")

        let newStyle = saved("solo", "quality")
        let plan = ModuleOrigin.legacySettings(
            saved: ["moduleSetting.com.example.src.token", "moduleSetting.solo.quality", "moduleSetting.gone.key",
                    "AMRModuleRolesOff.v1", newStyle],
            installed: [(moduleID: "com.example.src", origin: here, keys: ["token"]),
                        (moduleID: "com.example", origin: there, keys: ["src.token"]),
                        (moduleID: "solo", origin: here, keys: ["quality"])])
        #expect(plan.copy["moduleSetting.solo.quality"] == newStyle, "an installed module keeps the settings it saved before")
        #expect(plan.copy["moduleSetting.com.example.src.token"] == nil,
                "a saved setting two installed modules could claim goes to neither")
        #expect(plan.copy.count == 1, "only settings an installed module declares are carried over")
        #expect(Set(plan.drop) == ["moduleSetting.com.example.src.token", "moduleSetting.solo.quality", "moduleSetting.gone.key"],
                "every old-style setting is deleted, and nothing else")
    }
}
