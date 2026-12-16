import Foundation
import Testing
@testable import BackroomCore

struct ModuleReviewTests {
    private let ours = "https://raw.githubusercontent.com/backroom-app/lyrics/main/modules/lyrics.js"
    private let theirs = "https://example.com/modules/scrobbler.js"

    @Test func whoMadeIt() {
        #expect(ModuleReview.of(sourceURL: ours, hosts: ["lrclib.net"], previous: nil).verified, "our own modules are marked as made by Backroom")
        #expect(!ModuleReview.of(sourceURL: theirs, hosts: ["a.example"], previous: nil).verified, "anyone else's module is Unverified")
        #expect(!ModuleReview.of(sourceURL: "https://raw.githubusercontent.com/backroom-app.evil/x/main/m.js", hosts: [], previous: nil).verified, "a look-alike account is Unverified")
        #expect(!ModuleReview.of(sourceURL: "http://raw.githubusercontent.com/backroom-app/lyrics/main/m.js", hosts: [], previous: nil).verified, "only the https address counts as ours")
        #expect(ModuleReview.of(sourceURL: theirs, hosts: [], previous: nil).lines.first == "Unverified: Backroom didn't make or check this module.", "the first line says who made it")
    }

    @Test func servers() {
        #expect(ModuleReview.of(sourceURL: theirs, hosts: [], previous: nil).lines.contains("Doesn't connect to any server."), "an empty list says so")
        #expect(ModuleReview.of(sourceURL: theirs, hosts: ["b.example", "a.example"], previous: nil).lines.contains("Talks to: a.example, b.example."), "a list names each server")
    }

    @Test func whatItGets() {
        let lines = ModuleReview.of(sourceURL: theirs, hosts: ["a.example"], previous: nil).lines
        #expect(lines.contains(ModuleReview.gets), "every review says what a module is given")
        #expect(ModuleReview.gets.contains("Never your library"), "and what it never gets")
    }

    @Test func updates() {
        let before = ModuleReview.Previous(url: theirs, hosts: ["a.example"])
        let same = ModuleReview.of(sourceURL: theirs, hosts: ["a.example"], previous: before)
        #expect(same.changes.isEmpty, "the same servers from the same address change nothing")
        let more = ModuleReview.of(sourceURL: theirs, hosts: ["a.example", "c.example"], previous: before)
        #expect(more.changes == ["New servers since you installed it: c.example."], "new servers are named")
        let fewer = ModuleReview.of(sourceURL: theirs, hosts: [], previous: before)
        #expect(fewer.changes.isEmpty, "fewer servers is not a risk")
        let unknown = ModuleReview.of(sourceURL: theirs, hosts: ["c.example"], previous: .init(url: theirs, hosts: nil))
        #expect(unknown.changes.isEmpty, "with nothing saved from before, there is nothing to compare")
    }

    @Test func replacing() {
        let moved = ModuleReview.of(sourceURL: theirs, hosts: ["a.example"],
                                    previous: .init(url: ours, hosts: ["a.example"]))
        #expect(moved.changes == ["Replaces the copy installed from raw.githubusercontent.com, and starts with empty settings."], "a module with the same name from another address says it replaces the installed one")
        #expect(moved.lines.suffix(1) == moved.changes[...], "changes come last")
    }

    @Test func aModuleThatAsksForYourServerSaysSo() {
        let theirs = "https://raw.githubusercontent.com/someone/soulseek/main/soulseek.js"
        let lines = ModuleReview.of(sourceURL: theirs, hosts: [], previous: nil, asksForServer: true).lines
        #expect(lines.contains(ModuleReview.ownServer), "a module with a server setting says it reaches the server you type")
        #expect(!lines.contains("Doesn't connect to any server."), "and never that it connects to none")
        #expect(lines.contains("Talks to no server of its own."))
        #expect(ModuleReview.of(sourceURL: theirs, hosts: ["a.example"], previous: nil, asksForServer: true).lines
            .contains("Talks to: a.example."), "its listed servers are still named")
    }
}
