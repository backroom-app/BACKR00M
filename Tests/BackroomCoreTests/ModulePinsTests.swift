import Foundation
import Testing
@testable import BackroomCore

struct ModulePinsTests {
    @Test func everyDefaultModuleIsPinnedToOneCommitAndItsBytes() {
        for module in DefaultModules.all {
            let pin = ModulePins.pin(for: module.url)
            #expect(pin != nil, "\(module.id): a push to main reached every new install with no check")
            #expect(pin?.commit.count == 40, "\(module.id): the pin names the commit it was read from")
            #expect(pin?.sha256.count == 64, "\(module.id): the pin holds the file's SHA-256")
        }
    }

    @Test func importScrobblingAndCoverArtArePinnedNowTheirReposExist() {
        for module in DefaultModules.later {
            let pin = ModulePins.pin(for: module.url)
            #expect(pin != nil, "\(module.id): its backroom-app repo exists, so new installs get it from a pinned copy")
            #expect(pin?.commit.count == 40, "\(module.id): the pin names the commit it was read from")
            #expect(pin?.sha256.count == 64, "\(module.id): the pin holds the file's SHA-256")
            #expect(pin?.media == [], "\(module.id): every address it hands back is on its own hosts")
        }
    }

    @Test func onlyThePinnedBytesInstall() throws {
        let pin = try #require(ModulePins.pin(for: ModuleMoves.lyrics), "the lyrics default is pinned")
        #expect(ModulePins.problem(url: ModuleMoves.lyrics, sha256: pin.sha256) == nil)
        #expect(ModulePins.problem(url: ModuleMoves.lyrics, sha256: pin.sha256.uppercased()) == nil)
        let changed = ModulePins.problem(url: ModuleMoves.lyrics, sha256: String(repeating: "0", count: 64))
        #expect(changed != nil, "a changed copy on main is not installed until a Backroom update checks it")
        #expect(changed?.contains("Backroom update") == true, "the notice says how the update comes")
        #expect(ModulePins.problem(url: "https://example.com/m.js", sha256: "00") == nil, "a module you add yourself is not pinned")
    }

    @Test func aPinnedDefaultNamesTheServersItsAddressesComeFrom() {
        #expect(ModulePins.media(for: ModuleMoves.youtubeMusicDirect).contains("googlevideo.com"),
                "YouTube's streams come from per-song googlevideo.com servers")
        #expect(ModulePins.media(for: ModuleMoves.trackers).contains("pillows.su"))
        #expect(ModulePins.media(for: "https://example.com/m.js").isEmpty, "only a pinned copy gets servers from Backroom")
    }
}
