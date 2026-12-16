import Foundation
import Testing
@testable import BackroomCore

struct ModuleKindTests {
    @Test func everyCapabilityHasAKind() {
        for capability in ModuleCapability.all {
            #expect(ModuleCapability.kind(of: capability) != nil, "\(capability) has no kind, so What the Icons Mean would not explain it")
        }
        #expect(ModuleCapability.kind(of: "made-up") == nil)
    }

    @Test func everyKindHasHelp() {
        for kind in ModuleKind.allCases {
            let help = kind.help
            #expect(!help.title.isEmpty && !help.icon.isEmpty && !help.does.isEmpty && !help.cannot.isEmpty, "\(kind) needs a title, icon, what it does and what it can't do")
        }
        let icons = ModuleKind.allCases.map(\.help.icon)
        #expect(Set(icons).count == icons.count, "each kind has its own icon, so a row's icons say what it does")
        #expect(!ModuleKind.allCases.map(\.help.icon).contains(ModuleKind.rulesIcon))
        #expect(ModuleKind.rules.count >= 6, "hosts, review, pins, asking again, sealed keys, what modules never get and Network Activity")
    }

    @Test func everyKindIsReachable() {
        let reached = Set(ModuleCapability.all.compactMap(ModuleCapability.kind(of:)))
        #expect(reached == Set(ModuleKind.allCases), "a kind no capability maps to never shows on a module row")
    }

    @Test func capabilitiesComeFromExports() {
        let lyricsModule: Set = ["getLyrics", "getMeanings", "getArtistBio"]
        #expect(ModuleCapability.of(has: lyricsModule.contains) == ["lyrics", "artistBio", "meanings"])
        #expect(ModuleKind.kinds(capabilities: ["lyrics", "artistBio", "meanings"]) == [.lyrics, .genius])
        let source: Set = ["searchTracks", "getAlbum", "getAnimatedArtistArtwork"]
        #expect(ModuleCapability.of(has: source.contains) == ["search", "album", "animatedArtwork"])
        #expect(ModuleCapability.of(has: { $0 == "readFile" }) == ["import"], "a module with only readFile still imports")
        #expect(ModuleCapability.of(has: { _ in false }).isEmpty)
    }

    @Test func typesNeedTheirExport() {
        #expect(ModuleKind.typeProblem(type: "LYRICS", capabilities: ["meanings"], shown: "Words") == "Words: a lyrics module must export `getLyrics`.")
        #expect(ModuleKind.typeProblem(type: "LYRICS", capabilities: ["lyrics"], shown: "Words") == nil)
        #expect(ModuleKind.typeProblem(type: "MODULE", capabilities: [], shown: "S") == "S: a source module must export `searchTracks`.")
        #expect(ModuleKind.typeProblem(type: nil, capabilities: [], shown: "S") == nil)
        #expect(ModuleKind.typeProblem(type: "COVERS", capabilities: ["web"], shown: "C") == "C: a covers module must export `getCovers`.")
        #expect(ModuleKind.typeProblem(type: "SCROBBLE", capabilities: [], shown: "S") == "S: a scrobble module must export `scrobble`.")
        #expect(ModuleKind.typeProblem(type: "IMPORT", capabilities: ["import"], shown: "I") == nil)
        #expect(ModuleKind.typeProblem(type: "IMPORT", capabilities: [], shown: "I") == "I: an import module must export `readPage` or `readFile`.")
        #expect(ModuleKind.typeProblem(type: "OTHER", capabilities: [], shown: "S") == nil)
    }
}
