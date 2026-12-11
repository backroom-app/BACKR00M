import Foundation
import Testing
@testable import BackroomCore

struct ModuleSettingsSealedTests {
    private let here = ModuleOrigin.hex([UInt8](repeating: 0x11, count: 32))
    private let there = ModuleOrigin.hex([UInt8](repeating: 0x22, count: 32))

    private func namespace(_ moduleID: String, _ origin: String? = nil) -> String {
        ModuleOrigin.settings(moduleID: moduleID, origin: origin ?? here)
    }

    private func saved(_ moduleID: String, _ key: String, from origin: String? = nil) -> String {
        ModuleOrigin.setting(key, in: namespace(moduleID, origin))
    }

    private final class SettingsFile {
        var values: [String: Any]
        init(_ values: [String: Any]) { self.values = values }
        var keys: [String] { Array(values.keys) }
        func string(_ key: String) -> String? { values[key] as? String }
        func remove(_ key: String) { values[key] = nil }
    }

    private final class SealedFile {
        var values: [String: String]
        var isOpen = true
        var opened = 0
        init(_ values: [String: String] = [:]) { self.values = values }
        func update(_ change: (inout [String: String]) -> Void) -> Bool {
            opened += 1
            guard isOpen else { return false }
            change(&values)
            return true
        }
    }

    private func seal(_ plain: SettingsFile, _ sealed: SealedFile) {
        ModuleOrigin.sealPlainSettings(keys: plain.keys, plain: plain.string, drop: plain.remove) { sealed.update($0) }
    }

    @Test func sealedSettings() {
        let token = saved("ytm", "apiKey")
        #expect(ModuleOrigin.sealed(token).hasPrefix(ModuleOrigin.sealedPrefix), "a module setting's sealed name starts with the module prefix")
        #expect(ModuleOrigin.sealed(token) != token, "a module setting's sealed name is not its settings.json name")
        #expect(ModuleOrigin.sealed(saved("ytm", "apiKey")) != ModuleOrigin.sealed(saved("ytm", "apiKey", from: there)),
                "a module from another address with the same id has its own sealed settings")
        #expect(ModuleOrigin.sealed(saved("ytm", "a")) != ModuleOrigin.sealed(saved("ytm", "b")), "every setting key gets its own sealed name")
        for other in ["credentials.masterkey", "lastfm.apiSecret", "lastfm.session.key", "spotify.clientSecret",
                      "create.session", "create.password"] {
            #expect(!other.hasPrefix(ModuleOrigin.sealedPrefix), "the app's other sealed secret \(other) is outside the module settings")
        }
        let everyA = ModuleOrigin.sealed(ModuleOrigin.everySetting(moduleID: "a"))
        #expect(ModuleOrigin.sealed(saved("a", "k")).hasPrefix(everyA) && ModuleOrigin.sealed(saved("a", "k", from: there)).hasPrefix(everyA),
                "removing a module reaches its sealed settings from every address")
        #expect(!ModuleOrigin.sealed(saved("a.b", "k")).hasPrefix(everyA) && !ModuleOrigin.sealed(saved("a-b", "k")).hasPrefix(everyA),
                "removing a module leaves the sealed settings of modules with longer ids alone")

        let cleared = saved("ytm", "cookie")
        let quality = saved("ytm", "quality")
        let changedSince = saved("web", "token")
        let plain = SettingsFile([token: "SECRET-TOKEN", cleared: "", quality: "LOSSLESS", changedSince: "OLD",
                                  "AMRModuleSettingsByAddress.v1": true, "appearance": "dark"])
        let sealed = SealedFile([ModuleOrigin.sealed(changedSince): "NEW", "spotify.clientSecret": "S"])
        seal(plain, sealed)
        #expect(sealed.values[ModuleOrigin.sealed(token)] == "SECRET-TOKEN", "a module's API key typed before the change is sealed")
        #expect(sealed.values[ModuleOrigin.sealed(quality)] == "LOSSLESS", "a module's quality choice is carried over")
        #expect(sealed.values[ModuleOrigin.sealed(cleared)] == "", "a setting cleared on purpose stays cleared and doesn't fall back to its default")
        #expect(sealed.values[ModuleOrigin.sealed(changedSince)] == "NEW", "a value already sealed is newer than the plain copy and is kept")
        #expect(sealed.values["spotify.clientSecret"] == "S", "the app's other sealed secrets are left alone")
        #expect(!plain.keys.contains { $0.hasPrefix(ModuleOrigin.settingPrefix) }, "no module setting stays in settings.json after the move")
        #expect(plain.values["appearance"] as? String == "dark" && plain.values["AMRModuleSettingsByAddress.v1"] as? Bool == true,
                "settings that are not module setting values stay in settings.json")

        let opened = sealed.opened
        seal(plain, sealed)
        #expect(sealed.opened == opened, "once everything is sealed, later launches don't open the sealed store")

        let locked = SealedFile()
        locked.isOpen = false
        let waiting = SettingsFile([token: "SECRET-TOKEN", quality: "HIGH"])
        seal(waiting, locked)
        #expect(waiting.string(token) == "SECRET-TOKEN" && waiting.string(quality) == "HIGH",
                "when the sealed store can't be opened, the plain values stay until a later launch can move them")
        locked.isOpen = true
        seal(waiting, locked)
        #expect(locked.values[ModuleOrigin.sealed(token)] == "SECRET-TOKEN" && waiting.string(token) == nil,
                "the next launch that can open the sealed store moves them")

        var store: [String: String] = [
            ModuleOrigin.sealed(saved("m", "apiKey", from: here)): "K",
            ModuleOrigin.sealed(saved("m", "quality", from: here)): "OLD",
            ModuleOrigin.sealed(saved("m", "quality", from: there)): "KEPT",
            ModuleOrigin.sealed(saved("m.x", "apiKey", from: here)): "OTHER",
        ]
        ModuleOrigin.moveSealed(&store, from: namespace("m", here), to: namespace("m", there))
        #expect(store[ModuleOrigin.sealed(saved("m", "apiKey", from: there))] == "K", "a module moved to a new address keeps its sealed settings")
        #expect(store[ModuleOrigin.sealed(saved("m", "quality", from: there))] == "KEPT", "a sealed setting already at the new address is kept")
        #expect(store[ModuleOrigin.sealed(saved("m", "apiKey", from: here))] == nil
                && store[ModuleOrigin.sealed(saved("m", "quality", from: here))] == nil, "nothing stays under the old address")
        #expect(store[ModuleOrigin.sealed(saved("m.x", "apiKey", from: here))] == "OTHER", "moving a module leaves other modules alone")
        let before = store
        ModuleOrigin.moveSealed(&store, from: namespace("m", there), to: namespace("m", there))
        #expect(store == before, "moving to the same address changes nothing")
    }
}
