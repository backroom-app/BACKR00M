import Foundation

var failures = 0
func check(_ ok: Bool, _ name: String) { if !ok { print("FAIL \(name)"); failures += 1 } }

let victim = [UInt8](repeating: 0xab, count: 32)
var twin = victim
twin[31] = 0x00

check(ModuleOrigin.hex(victim).count == 64, "the origin keeps the whole SHA-256 digest")
check(ModuleOrigin.hex([0x00, 0x0f, 0xff]) == "000fff", "the origin is lowercase hex, two digits a byte")
check(ModuleOrigin.storage(moduleID: "victim", origin: ModuleOrigin.hex(victim))
      != ModuleOrigin.storage(moduleID: "victim", origin: ModuleOrigin.hex(twin)),
      "two addresses whose hashes share their first bytes get different storage")
check(ModuleOrigin.storage(moduleID: "a", origin: "00") == "a@00.", "storage keys read id@origin.")

let mine = ModuleOrigin.storage(moduleID: "a", origin: ModuleOrigin.hex(victim)) + "token"
let other = ModuleOrigin.storage(moduleID: "a", origin: ModuleOrigin.hex(twin)) + "token"
let longer = ModuleOrigin.storage(moduleID: "a.b", origin: ModuleOrigin.hex(victim)) + "token"
let dashed = ModuleOrigin.storage(moduleID: "a-b", origin: ModuleOrigin.hex(victim)) + "token"
let every = ModuleOrigin.anyOrigin(moduleID: "a")
check(mine.hasPrefix(every) && other.hasPrefix(every), "forgetting a module reaches its storage from every address")
check(!longer.hasPrefix(every) && !dashed.hasPrefix(every), "forgetting a module leaves modules with longer ids alone")

if failures > 0 { print("\(failures) failed"); exit(1) }
print("ok: module origin")
