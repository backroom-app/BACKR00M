import Foundation
import Testing
@testable import BackroomCore

struct ModuleHostsTests {
    private static let apple = ["music.apple.com", "amp-api.music.apple.com"]

    private func allowed(_ text: String, _ hosts: [String] = apple) -> Bool {
        guard let url = URL(string: text) else { return false }
        return ModuleHosts.allows(url, hosts: hosts)
    }

    @Test func aListIsReadAsServerNames() {
        #expect(ModuleHosts.listed(["music.apple.com", "AMP-API.Music.Apple.com."]) == .hosts(Self.apple),
                "names are kept lowercase, without the trailing dot")
        #expect(ModuleHosts.listed([String]()) == .hosts([]), "a module may talk to no server")
        #expect(ModuleHosts.listed(nil) == .missing, "no list at all is not an empty list")
        #expect(ModuleHosts.loadProblem(.missing) == ModuleHosts.missingList, "a module without a list does not load")
        #expect(ModuleHosts.loadProblem(.hosts(Self.apple)) == nil)
    }

    @Test func onlyExactServerNamesMayBeListed() {
        for entry in ["*.apple.com", "1.2.3.4", "127.0.0.1", "::1", "[::1]", "localhost", "https://music.apple.com",
                      "music.apple.com:8443", "music.apple.com/path", "music apple.com", "-bad.example.com", "", "2130706433", "0x7f000001"] {
            #expect(ModuleHosts.listed([entry]) == .notAServer(entry), "\(entry) is not a server name")
            #expect(ModuleHosts.name(entry) == nil, "\(entry) is not a server name")
        }
        #expect(ModuleHosts.listed(["music.apple.com", 42]) == .notAServer("42"), "one bad entry refuses the list")
        #expect(ModuleHosts.loadProblem(.notAServer("*.apple.com"))?.contains("*.apple.com") == true,
                "the problem names the entry")
    }

    @Test func onlyTheListedServersAreReached() {
        #expect(allowed("https://music.apple.com/us/album/1"))
        #expect(!allowed("http://music.apple.com/"), "plain http is never reached")
        #expect(allowed("https://amp-api.music.apple.com/v1/catalog/us/songs/1"))
        #expect(!allowed("https://evil.example.net/steal"), "an unlisted server is refused")
        #expect(!allowed("https://music.apple.com/", []), "an empty list reaches nothing")
    }

    @Test func aSubdomainOrParentIsAnotherServer() {
        #expect(!allowed("https://beta.music.apple.com/"), "a subdomain of a listed server is not listed")
        #expect(!allowed("https://apple.com/"), "the parent of a listed server is not listed")
        #expect(!allowed("https://music.apple.com.evil.net/"), "a listed name inside another server")
        #expect(!allowed("https://evilmusic.apple.com/"))
        #expect(!allowed("https://xmusic.apple.com/"))
    }

    @Test func caseAndTheTrailingDotDoNotMatter() {
        #expect(allowed("https://MUSIC.Apple.com/"))
        #expect(allowed("https://music.apple.com./"))
    }

    @Test func addressesByNumberAreRefused() {
        let numbers = ["127.0.0.1", "10.0.0.1", "::1", "[::1]", "2130706433", "0x7f000001", "127.1"]
        for text in ["https://127.0.0.1/", "http://10.0.0.1/", "http://[::1]/", "http://2130706433/",
                     "http://0x7f000001/", "http://127.1/", "http://[::ffff:127.0.0.1]/"] {
            #expect(!allowed(text, Self.apple + numbers), "\(text) is an address, never a listed server")
        }
    }

    @Test func onlyTheSchemesUsualPortIsReached() {
        #expect(allowed("https://music.apple.com:443/"))
        #expect(!allowed("http://music.apple.com:80/"), "plain http is never reached, on any port")
        #expect(!allowed("https://music.apple.com:8443/"), "another port is another service")
        #expect(!allowed("http://music.apple.com:443/"))
        #expect(!allowed("https://music.apple.com:0/"))
    }

    @Test func otherSchemesAndHiddenNamesAreRefused() {
        #expect(!allowed("ftp://music.apple.com/"))
        #expect(!allowed("file:///etc/passwd"))
        #expect(!allowed("ws://music.apple.com/"))
        #expect(!allowed("https://music.apple.com@evil.net/"), "the server is evil.net, not music.apple.com")
        #expect(!allowed("https://user:pass@music.apple.com/"), "no sign-in names inside an address")
        #expect(!allowed("https://music%2Eapple.com/"), "an encoded name is refused")
        #expect(!allowed("https:///music.apple.com"))
    }

    @Test func redirectsStayOnListedServers() {
        let from = URL(string: "https://music.apple.com/a")!
        func to(_ text: String) -> Bool { ModuleHosts.allowsRedirect(from: from, to: URL(string: text)!, hosts: Self.apple) }
        #expect(to("https://music.apple.com/b"))
        #expect(to("https://amp-api.music.apple.com/b"), "to another listed server")
        #expect(!to("https://evil.example.net/"), "a redirect to an unlisted server is refused")
        #expect(!to("https://cdn.music.apple.com/"), "a redirect to a subdomain is refused")
        #expect(!to("https://127.0.0.1/"), "a redirect to an address is refused")
        #expect(!to("http://music.apple.com/b"), "https never drops to http on a redirect")
        let plain = URL(string: "http://music.apple.com/a")!
        #expect(ModuleHosts.allowsRedirect(from: plain, to: URL(string: "https://music.apple.com/a")!, hosts: Self.apple))
    }

    @Test func settingsShowWhichServersAModuleTalksTo() {
        #expect(ModuleHosts.talksTo(["music.apple.com", "amp-api.music.apple.com"]) == "amp-api.music.apple.com, music.apple.com")
        #expect(ModuleHosts.talksTo([]) == "No servers")
    }

    @Test func aRefusalNamesTheServer() {
        #expect(ModuleHosts.refusal(URL(string: "https://evil.example.net/x")!).contains("evil.example.net"))
    }

    @Test func newServersAreAskedAbout() {
        let both = ["a.example.com", "b.example.com"]
        #expect(ModuleHostConsent.asks(declared: both, allowed: nil, verified: false, automatic: false) == both,
                "a new module asks about every server")
        #expect(ModuleHostConsent.asks(declared: both, allowed: ["a.example.com"], verified: false, automatic: false)
                == ["b.example.com"], "an update asks about the server it adds")
        #expect(ModuleHostConsent.asks(declared: both, allowed: both, verified: false, automatic: true) == [],
                "nothing new, nothing asked")
        #expect(ModuleHostConsent.asks(declared: ["a.example.com"], allowed: both, verified: false, automatic: false) == [],
                "dropping a server asks nothing")
        #expect(ModuleHostConsent.asks(declared: both, allowed: nil, verified: false, automatic: true) == both,
                "an unverified module asks even when added by itself")
        #expect(ModuleHostConsent.asks(declared: both, allowed: nil, verified: true, automatic: false) == both,
                "a verified module the user adds still asks")
        #expect(ModuleHostConsent.asks(declared: both, allowed: nil, verified: true, automatic: true) == [],
                "a verified default added on its own asks nothing the first time")
        #expect(ModuleHostConsent.asks(declared: both, allowed: ["a.example.com"], verified: true, automatic: true)
                == ["b.example.com"], "a verified update that adds a server asks")
    }

    @Test func onlyAllowedServersAreReachable() {
        #expect(ModuleHostConsent.reachable(declared: ["a.example.com", "b.example.com"], allowed: ["a.example.com"])
                == ["a.example.com"])
        #expect(ModuleHostConsent.reachable(declared: ["a.example.com"], allowed: nil) == [], "nothing allowed, nothing reached")
        #expect(ModuleHostConsent.reachable(declared: ["a.example.com"], allowed: ["a.example.com", "c.example.com"])
                == ["a.example.com"], "an allowed server the module no longer lists is not reached")
    }

    @Test func theDefaultsAreVerified() {
        #expect(ModuleHostConsent.verified(ModuleMoves.lyrics))
        #expect(ModuleHostConsent.verified(ModuleMoves.webCatalog))
        #expect(!ModuleHostConsent.verified("https://example.com/modules/web.js"))
        #expect(ModuleHostConsent.key(for: ModuleMoves.lyrics) != ModuleHostConsent.key(for: ModuleMoves.webCatalog))
    }

    @Test func handedBackAddresses() {
        let hosts = ["rr1.googlevideo.com", "i.ytimg.com"]
        let reply: [String: Any] = [
            "streamUrl": "https://rr1.googlevideo.com/videoplayback?id=1",
            "artwork": "https://evil.example/pixel.png?who=me",
            "title": "https://looks like a title",
            "tracks": [["albumCover": "https://i.ytimg.com/vi/a/hq.jpg"], ["albumCover": "//evil.example/x"]],
            "plain": "Song Title",
            "count": 3,
        ]
        let clean = ModuleHosts.scrubbed(reply, hosts: hosts) as? [String: Any]
        #expect(clean?["streamUrl"] as? String == "https://rr1.googlevideo.com/videoplayback?id=1", "a listed server's address is kept")
        #expect(clean?["artwork"] as? String == "", "an address on another server is blanked")
        #expect(clean?["title"] as? String == "", "text that starts like an address but doesn't parse is blanked")
        let tracks = clean?["tracks"] as? [[String: Any]]
        #expect(tracks?.first?["albumCover"] as? String == "https://i.ytimg.com/vi/a/hq.jpg", "lists inside replies are checked")
        #expect(tracks?.last?["albumCover"] as? String == "", "an address with no scheme is blanked")
        #expect(clean?["plain"] as? String == "Song Title", "plain text stays")
        #expect(clean?["count"] as? Int == 3, "numbers stay")
        #expect(ModuleHosts.passes(URL(string: "https://evil.example/")!, hosts: hosts) == nil, "a handed-back stream on another server is refused")
        #expect(ModuleHosts.passes(URL(string: "https://i.ytimg.com/a.jpg")!, hosts: hosts) != nil, "and one on a listed server passes")
    }

    @Test func theUsersOwnServerIsReachedOnlyExactly() {
        guard let server = try? ModuleServer.read("http://192.168.1.20:5030").get() else { Issue.record("no server"); return }
        let reach = { (text: String) in ModuleHosts.allows(URL(string: text)!, hosts: Self.apple, servers: [server]) }
        #expect(reach("http://192.168.1.20:5030/api/v0/searches"), "the address the user typed is reached")
        #expect(reach("https://music.apple.com/"), "listed servers still are")
        #expect(!reach("http://192.168.1.20:22/"), "another port on that machine is not")
        #expect(!reach("http://192.168.1.21:5030/"), "another machine is not")
        #expect(!reach("http://music.apple.com/"), "a listed server over plain http is not")
        #expect(!ModuleHosts.allows(URL(string: "http://192.168.1.20:5030/")!, hosts: Self.apple),
                "without the user's server nothing by number is reached")
        #expect(ModuleHosts.handsBack(URL(string: "http://192.168.1.20:5030/Music/a.flac")!, hosts: [], servers: [server]))
        #expect(!ModuleHosts.handsBack(URL(string: "http://192.168.1.20:8080/Music/a.flac")!, hosts: [], servers: [server]))
        #expect(ModuleHosts.allowsRedirect(from: URL(string: "http://192.168.1.20:5030/a")!,
                                           to: URL(string: "http://192.168.1.20:5030/b")!, hosts: [], servers: [server]))
        #expect(!ModuleHosts.allowsRedirect(from: URL(string: "http://192.168.1.20:5030/a")!,
                                            to: URL(string: "http://192.168.1.1/")!, hosts: [], servers: [server]),
                "a redirect to the router is refused")
    }
}
