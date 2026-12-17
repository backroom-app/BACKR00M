import Foundation
import Testing
@testable import BackroomCore

struct ModuleOriginTests {
    @Test func moduleOrigin() {
        let victim = [UInt8](repeating: 0xab, count: 32)
        var twin = victim
        twin[31] = 0x00

        #expect(ModuleOrigin.hex(victim).count == 64, "the origin keeps the whole SHA-256 digest")
        #expect(ModuleOrigin.hex([0x00, 0x0f, 0xff]) == "000fff", "the origin is lowercase hex, two digits a byte")
        #expect(ModuleOrigin.storage(moduleID: "victim", origin: ModuleOrigin.hex(victim)) != ModuleOrigin.storage(moduleID: "victim", origin: ModuleOrigin.hex(twin)), "two addresses whose hashes share their first bytes get different storage")
        #expect(ModuleOrigin.storage(moduleID: "a", origin: "00") == "a@00.", "storage keys read id@origin.")

        let mine = ModuleOrigin.storage(moduleID: "a", origin: ModuleOrigin.hex(victim)) + "token"
        let other = ModuleOrigin.storage(moduleID: "a", origin: ModuleOrigin.hex(twin)) + "token"
        let longer = ModuleOrigin.storage(moduleID: "a.b", origin: ModuleOrigin.hex(victim)) + "token"
        let dashed = ModuleOrigin.storage(moduleID: "a-b", origin: ModuleOrigin.hex(victim)) + "token"
        let every = ModuleOrigin.anyOrigin(moduleID: "a")
        #expect(mine.hasPrefix(every) && other.hasPrefix(every), "forgetting a module reaches its storage from every address")
        #expect(!longer.hasPrefix(every) && !dashed.hasPrefix(every), "forgetting a module leaves modules with longer ids alone")
    }
}
