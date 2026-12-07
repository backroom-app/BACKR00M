import Foundation

var failures = 0
func check(_ ok: Bool, _ name: String) { if !ok { print("FAIL \(name)"); failures += 1 } }

let here = ModuleOrigin.hex([UInt8](repeating: 0x11, count: 32))
let there = ModuleOrigin.hex([UInt8](repeating: 0x22, count: 32))
func stored(_ moduleID: String, _ key: String, from origin: String = here) -> String {
    ModuleOrigin.stored(key, in: ModuleOrigin.storage(moduleID: moduleID, origin: origin))
}

final class SealedFile {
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

final class Defaults {
    var values: [String: String]
    init(_ values: [String: String]) { self.values = values }
    func remove(_ key: String) { values[key] = nil }
}

func seal(_ plain: Defaults, _ sealed: SealedFile) -> Bool {
    ModuleOrigin.sealPlainStorage(plain.values, drop: plain.remove) { sealed.update($0) }
}

check(stored("ytm", "visitor") == "moduleStorage.ytm@\(here).visitor",
      "a module's stored value keeps the name it had in UserDefaults, so moved values are found")
check(stored("ytm", "visitor") != stored("ytm", "visitor", from: there),
      "a module from another address with the same id has its own storage")
check(stored("ytm", "a") != stored("ytm", "b"), "every storage key gets its own name")
check(!stored("ytm", "k").hasPrefix(ModuleOrigin.sealedPrefix) && !stored("ytm", "k").hasPrefix(ModuleOrigin.settingPrefix),
      "module storage never mixes with module settings in the sealed store")
for other in ["credentials.masterkey", "lastfm.apiKey", "lastfm.apiSecret", "lastfm.session.key", "lastfm.session.name",
              "spotify.clientSecret", "create.password"] {
    check(!other.hasPrefix(ModuleOrigin.storagePrefix), "the app's other sealed secret \(other) is outside module storage")
}
let everyA = ModuleOrigin.everyStored(moduleID: "a")
check(stored("a", "k").hasPrefix(everyA) && stored("a", "k", from: there).hasPrefix(everyA),
      "removing a module reaches its storage from every address")
check(!stored("a.b", "k").hasPrefix(everyA) && !stored("a-b", "k").hasPrefix(everyA),
      "removing a module leaves the storage of modules with longer ids alone")

let token = stored("ytm", "token")
let blank = stored("ytm", "blank")
let newer = stored("web", "visitor")
let plain = Defaults([token: "SECRET-TOKEN", blank: "", newer: "OLD", "appearance": "dark",
                      "lastfm.apiKey": "not a module value"])
let sealed = SealedFile([newer: "NEW", "lastfm.apiSecret": "kept"])
sealed.isOpen = false
check(!seal(plain, sealed), "a locked sealed store reports that nothing moved")
check(plain.values[token] == "SECRET-TOKEN", "a value stays where it is while the sealed store is locked")
check(sealed.values[token] == nil, "nothing is half moved while the sealed store is locked")

sealed.isOpen = true
check(seal(plain, sealed), "module storage moves once the sealed store opens")
check(sealed.values[token] == "SECRET-TOKEN", "a module's stored token moves into the sealed store")
check(sealed.values[blank] == "", "an empty stored value moves too and still reads back empty")
check(sealed.values[newer] == "NEW", "a value already in the sealed store is never replaced by an older plain one")
check(sealed.values["lastfm.apiSecret"] == "kept", "the sealed store's other secrets are left alone")
check(sealed.values["appearance"] == nil && sealed.values["lastfm.apiKey"] == nil, "only module storage moves")
check(plain.values[token] == nil && plain.values[blank] == nil && plain.values[newer] == nil,
      "module storage is gone from UserDefaults once sealed")
check(plain.values["appearance"] == "dark" && plain.values["lastfm.apiKey"] == "not a module value",
      "other UserDefaults values are left alone")

let opened = sealed.opened
check(seal(plain, sealed), "a second move with nothing left succeeds")
check(sealed.opened == opened, "with nothing left in UserDefaults the sealed store is not opened again")

if failures > 0 { print("\(failures) failed"); exit(1) }
print("ok: module storage sealed")
