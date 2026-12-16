import Foundation
import Testing
@testable import BackroomCore

struct ScrobbleAnswerTests {
    @Test func moduleAnswersRead() {
        #expect(ScrobbleAnswer.of(["accepted": 3, "ignored": 1], asked: 4) == .sent(accepted: 3, ignored: 1))
        #expect(ScrobbleAnswer.of(["accepted": 2], asked: 2) == .sent(accepted: 2, ignored: 0))
        #expect(ScrobbleAnswer.of(["signedOut": true], asked: 2) == .signedOut, "a session the service forgot stops the queue until the user signs in again")
        #expect(ScrobbleAnswer.of(["retry": true], asked: 2) == .retry, "a busy service keeps the plays for later")
        #expect(ScrobbleAnswer.of(["rejected": true], asked: 2) == .rejected)
    }

    @Test func aBrokenAnswerIsNoAnswer() {
        #expect(ScrobbleAnswer.of(nil, asked: 1) == nil, "no answer means the module failed, so Backroom's own Last.fm code sends instead")
        #expect(ScrobbleAnswer.of("ok", asked: 1) == nil)
        #expect(ScrobbleAnswer.of([String: Any](), asked: 1) == nil)
        #expect(ScrobbleAnswer.of(["accepted": -1], asked: 1) == nil)
        #expect(ScrobbleAnswer.of(["accepted": 5], asked: 2) == nil, "a module can't claim more plays than it was given")
    }

    @Test func playsCarryOnlySongFacts() {
        let item = ScrobbleItem(artist: "Daft Punk", track: "One More Time", album: "Discovery", albumArtist: nil,
                                timestamp: Date(timeIntervalSince1970: 1_000_000), duration: 320.4)
        let play = ScrobbleAnswer.play(item)
        #expect(Set(play.keys) == ["artist", "track", "album", "timestamp", "duration"])
        #expect(play["timestamp"] as? Int == 1_000_000)
        #expect(play["duration"] as? Int == 320)
    }

    @Test func targetsAreNamedSafely() {
        let targets = ScrobbleAnswer.targets([
            ["id": "listenbrainz", "name": "ListenBrainz", "ready": true],
            ["id": "../evil", "name": "Evil"],
            ["id": "listenbrainz", "name": "Again"],
            ["id": "lastfm", "name": "Last.fm\n\u{202E}x"],
        ])
        #expect(targets.map(\.id) == ["listenbrainz", "lastfm"], "a target id names a queue file, so only safe ids, once each")
        #expect(targets.map(\.ready) == [true, false])
        #expect(targets.last?.name == "Last.fm x")
        #expect(ScrobbleAnswer.targets("nope").isEmpty)
    }

    @Test func appKeysGoOnlyToPinnedBackroomModules() {
        let key = ModuleHandoff.Credential(name: "lastfmSession", value: "sk", hosts: ["ws.audioscrobbler.com"], signs: true)
        let pinned = ModuleMoves.lyrics
        #expect(ModuleHandoff.allowed(sourceURL: pinned, moduleHosts: ["ws.audioscrobbler.com"], credentials: [key]),
                "a pinned module made by Backroom may use a key Backroom holds")
        #expect(!ModuleHandoff.allowed(sourceURL: "https://raw.githubusercontent.com/backroom-app/scrobble/main/modules/x.js",
                                       moduleHosts: ["ws.audioscrobbler.com"], credentials: [key]), "not pinned yet: no keys")
        #expect(!ModuleHandoff.allowed(sourceURL: "https://example.com/scrobble.js", moduleHosts: ["ws.audioscrobbler.com"], credentials: [key]),
                "a module Backroom didn't make never gets a key Backroom holds")
        #expect(!ModuleHandoff.allowed(sourceURL: pinned, moduleHosts: ["lrclib.net"], credentials: [key]), "the key's server must be one the module lists")
        let empty = ModuleHandoff.Credential(name: "x", value: "", hosts: ["ws.audioscrobbler.com"], signs: false)
        #expect(!ModuleHandoff.allowed(sourceURL: pinned, moduleHosts: ["ws.audioscrobbler.com"], credentials: [empty]))
    }
}
