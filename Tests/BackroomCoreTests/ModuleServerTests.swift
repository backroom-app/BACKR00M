import Foundation
import Testing
@testable import BackroomCore

struct ModuleServerTests {
    private func read(_ text: String) -> ModuleServer? {
        try? ModuleServer.read(text).get()
    }

    private func problem(_ text: String) -> ModuleServer.Problem? {
        if case .failure(let problem) = ModuleServer.read(text) { return problem }
        return nil
    }

    @Test func aHomeAddressWithAPortIsKept() {
        let server = read("http://192.168.1.20:5030")
        #expect(server?.origin == "http://192.168.1.20:5030")
        #expect(server?.address == "http://192.168.1.20:5030")
        #expect(server?.isLocal == true)
    }

    @Test func aMissingSchemeIsHttpAtHomeAndHttpsElsewhere() {
        #expect(read("192.168.1.20:5030")?.origin == "http://192.168.1.20:5030")
        #expect(read("nas:5030")?.origin == "http://nas:5030")
        #expect(read("slskd.local")?.origin == "http://slskd.local:80")
        #expect(read("music.example.com")?.origin == "https://music.example.com:443", "off the home network the guess is https")
    }

    @Test func plainHttpOnlyOnTheHomeNetwork() {
        for local in ["http://10.0.0.5", "http://172.16.0.1", "http://172.31.255.255", "http://192.168.0.2:8080",
                      "http://100.64.0.1", "http://100.127.1.1", "http://169.254.1.1", "http://127.0.0.1:5030",
                      "http://nas", "http://slskd.local:5030"] {
            #expect(read(local) != nil, "\(local) is on the home network")
        }
        for away in ["http://music.example.com", "http://8.8.8.8", "http://172.32.0.1", "http://100.128.0.1",
                     "http://192.169.0.1", "http://slskd.ts.net", "http://nas.lan"] {
            #expect(problem(away) == .plainOffLocal, "\(away) needs https")
        }
        #expect(read("https://8.8.8.8:5031")?.origin == "https://8.8.8.8:5031", "https may go anywhere the user types")
        #expect(read("https://slskd.example.ts.net")?.origin == "https://slskd.example.ts.net:443")
    }

    @Test func aBasePathIsKeptWithoutItsLastSlash() {
        #expect(read("https://home.example.com/slskd/")?.address == "https://home.example.com:443/slskd")
        #expect(read("https://home.example.com/slskd/")?.origin == "https://home.example.com:443")
        #expect(problem("https://home.example.com/a/../b") == .notAnAddress)
    }

    @Test func badAddressesAreRefusedWithAReason() {
        #expect(problem("") == .empty)
        #expect(problem("   ") == .empty)
        #expect(problem("ftp://nas") == .notWeb)
        #expect(problem("javascript://x") == .notWeb)
        #expect(problem("http://me:pw@192.168.1.2") == .hasLogin)
        #expect(problem("http://192.168.1.2/?k=1") == .hasQuery)
        #expect(problem("http://192.168.1.2/#x") == .hasQuery)
        for bad in ["http://192.168.1", "http://192.168.1.256", "http://192.168.01.2", "http://1.2.3.4.5",
                    "http://[::1]:5030", "http://na s", "http://-nas", "http://nas_1", "http://%6eas",
                    "http://192.168.1.2:0", "http://192.168.1.2:70000", "http://2130706433"] {
            #expect(read(bad) == nil, "\(bad) is not a server address")
        }
    }

    @Test func aServerHoldsOnlyItsOwnSchemeHostAndPort() {
        guard let server = read("http://192.168.1.20:5030") else { Issue.record("no server"); return }
        #expect(server.holds(URL(string: "http://192.168.1.20:5030/api/v0/searches")!))
        #expect(server.holds(URL(string: "HTTP://192.168.1.20:5030/x")!))
        #expect(!server.holds(URL(string: "http://192.168.1.20/api")!), "another port is another server")
        #expect(!server.holds(URL(string: "https://192.168.1.20:5030/api")!), "another scheme is another server")
        #expect(!server.holds(URL(string: "http://192.168.1.21:5030/api")!))
        #expect(!server.holds(URL(string: "http://x@192.168.1.20:5030/api")!), "no name before an @")
        #expect(!server.holds(URL(string: "http://192.168.1.20.evil.com:5030/")!))
    }

    @Test func theUsualPortMatchesAnAddressWithoutOne() {
        guard let server = read("https://music.example.com") else { Issue.record("no server"); return }
        #expect(server.holds(URL(string: "https://music.example.com/a")!))
        #expect(server.holds(URL(string: "https://music.example.com:443/a")!))
        #expect(!server.holds(URL(string: "https://music.example.com:8443/a")!))
    }

    @Test func headersAreKeptOnlyForTheirServer() {
        guard let server = read("http://192.168.1.20:5030") else { Issue.record("no server"); return }
        var kept = ModuleServerHeaders()
        kept.keep(["X-API-Key": "k", "Range": "bytes=0-", "Host": "evil", "Cookie": "c", "Empty": ""], for: server)
        #expect(kept.headers(for: URL(string: "http://192.168.1.20:5030/file.flac")!) == ["X-API-Key": "k"],
                "range, host, cookie and empty headers are dropped")
        #expect(kept.headers(for: URL(string: "http://192.168.1.20:5031/file.flac")!) == nil)
        #expect(kept.holds(URL(string: "http://192.168.1.20:5030/")!))
        #expect(!kept.holds(URL(string: "https://www.googlevideo.com/")!))
    }

    @Test func waitingFollowsTheModuleWithinLimits() {
        var wait = ModuleWait()
        #expect(wait.next(asked: nil) == ModuleWait.usual)
        #expect(wait.next(asked: 0.1) == ModuleWait.shortestStep)
        #expect(wait.next(asked: 999) == ModuleWait.longestStep)
        #expect(wait.next(asked: .nan) == ModuleWait.usual)
        #expect(wait.next(asked: -5) == ModuleWait.usual)
    }

    @Test func waitingGivesUpAfterTheLongestTotal() {
        var wait = ModuleWait()
        var total: TimeInterval = 0
        var gaveUp = false
        for _ in 0..<1000 {
            guard let step = wait.next(asked: 30) else { gaveUp = true; break }
            total += step
        }
        #expect(gaveUp, "a song that never gets ready is given up on")
        #expect(total <= ModuleWait.longest)
        #expect(total > ModuleWait.longest - ModuleWait.longestStep)
    }
}
