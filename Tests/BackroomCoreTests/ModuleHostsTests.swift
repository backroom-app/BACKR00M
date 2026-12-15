import Foundation
import Testing
@testable import BackroomCore

struct ModuleHostsTests {
    private func url(_ text: String) -> URL { URL(string: text)! }

    @Test func listedHostsOnly() {
        let hosts = ModuleHosts.declared(["ws.audioscrobbler.com", "API.ListenBrainz.org."])
        #expect(hosts.allows(url("https://ws.audioscrobbler.com/2.0/")), "a listed host is reached")
        #expect(hosts.allows(url("https://api.listenbrainz.org/1/submit-listens")), "case and a trailing dot don't matter")
        #expect(!hosts.allows(url("https://evil.example/collect?x=1")), "a host not on the list is refused")
        #expect(!hosts.allows(url("https://ws.audioscrobbler.com.evil.example/")), "a name that only starts like a listed host is refused")
        #expect(!hosts.allows(url("https://sub.ws.audioscrobbler.com/")), "a subdomain needs its own entry")
        #expect(!hosts.allows(url("ftp://ws.audioscrobbler.com/")), "only web addresses")
    }

    @Test func subdomainEntries() {
        let hosts = ModuleHosts.declared(["*.googlevideo.com"])
        #expect(hosts.allows(url("https://rr3---sn-a.googlevideo.com/videoplayback")), "*. covers subdomains")
        #expect(hosts.allows(url("https://googlevideo.com/")), "*. covers the domain itself")
        #expect(!hosts.allows(url("https://notgooglevideo.com/")), "*. never matches a longer name")
    }

    @Test func badEntriesAllowNothing() {
        let hosts = ModuleHosts.declared(["*", "*.com", "", "https://a.example/path", "a.example:8080", "user@a.example"])
        #expect(hosts == .only([]), "wildcards, schemes, paths, ports and logins are not hosts")
        #expect(!hosts.allows(url("https://a.example/")), "a list of only bad entries reaches nothing")
    }

    @Test func undeclaredAndLoading() {
        #expect(ModuleHosts.declared(nil) == .any, "a module that lists no hosts is shown as reaching any server")
        #expect(ModuleHosts.declared(nil).allows(url("https://anything.example/")), "until every module lists its hosts, an unlisted module keeps working")
        #expect(!ModuleHosts.loading.allows(url("https://a.example/")), "nothing is fetched while a module is still loading")
        #expect(!ModuleHosts.declared(nil).allows(url("file:///etc/passwd")), "even an unlisted module reaches only web addresses")
    }

    @Test func plainWords() {
        #expect(ModuleHosts.declared(["b.example", "a.example"]).shown == ["a.example", "b.example"], "Talks to lists the hosts in order")
        #expect(ModuleHosts.declared(nil).shown.isEmpty, "an unlisted module shows no hosts")
        #expect(ModuleHosts.declared(nil).isOpen, "an unlisted module is flagged as reaching any server")
        #expect(!ModuleHosts.declared(["a.example"]).isOpen, "a listed module is not flagged")
        #expect(ModuleHosts.declared(["b.example", "a.example"]).talksTo == "a.example, b.example", "Talks To names each host")
        #expect(ModuleHosts.declared(nil).talksTo == "Any server", "an unlisted module says it reaches any server")
        #expect(ModuleHosts.declared([]).talksTo == "No servers", "an empty list says so")
        #expect(ModuleHosts.declared(nil).installNote != nil, "installing an unlisted module says what that means")
        #expect(ModuleHosts.declared(["a.example"]).installNote == nil, "a listed module installs without the note")
    }

    @Test func handedBackAddresses() {
        let hosts = ModuleHosts.declared(["*.googlevideo.com", "i.ytimg.com"])
        let reply: [String: Any] = [
            "streamUrl": "https://rr1.googlevideo.com/videoplayback?id=1",
            "artwork": "https://evil.example/pixel.png?who=me",
            "title": "https://looks like a title",
            "tracks": [["albumCover": "https://i.ytimg.com/vi/a/hq.jpg"], ["albumCover": "//evil.example/x"]],
            "plain": "Song Title",
            "count": 3,
        ]
        let clean = hosts.scrubbed(reply) as? [String: Any]
        #expect(clean?["streamUrl"] as? String == "https://rr1.googlevideo.com/videoplayback?id=1", "a listed server's address is kept")
        #expect(clean?["artwork"] as? String == "", "an address on another server is blanked")
        #expect(clean?["title"] as? String == "", "text that starts like an address but doesn't parse is blanked")
        let tracks = clean?["tracks"] as? [[String: Any]]
        #expect(tracks?.first?["albumCover"] as? String == "https://i.ytimg.com/vi/a/hq.jpg", "lists inside replies are checked")
        #expect(tracks?.last?["albumCover"] as? String == "", "an address with no scheme is blanked")
        #expect(clean?["plain"] as? String == "Song Title", "plain text stays")
        #expect(clean?["count"] as? Int == 3, "numbers stay")
        #expect(ModuleHosts.declared(nil).scrubbed("https://anything.example/") as? String == "https://anything.example/", "a module with no list is not changed yet")
        #expect(hosts.passes(URL(string: "https://evil.example/")!) == nil, "a handed-back stream on another server is refused")
        #expect(hosts.passes(URL(string: "https://i.ytimg.com/a.jpg")!) != nil, "and one on a listed server passes")
    }
}
