import Foundation
import Testing
@testable import BackroomCore

struct ModuleSecretsTests {
    func secrets(_ value: String = "tok-123456", hosts: [String] = ["api.genius.com"], signs: Bool = false) -> (ModuleSecrets, String) {
        var secrets = ModuleSecrets()
        let mark = secrets.placeholder(for: value, hosts: hosts, signs: signs, random: { "abc" })
        return (secrets, mark)
    }

    @Test func moduleNeverSeesTheValue() {
        let (_, mark) = secrets()
        #expect(!mark.contains("tok-123456"), "the module gets a stand-in, never the key")
        #expect(mark.hasPrefix(ModuleSecrets.opening) && mark.hasSuffix(ModuleSecrets.closing))
    }

    @Test func filledOnlyForItsOwnServer() {
        let (secrets, mark) = secrets()
        let request = ModuleSecrets.Request(url: "https://api.genius.com/search?q=x",
                                            headers: ["Authorization": "Bearer " + mark], body: nil)
        #expect(secrets.fill(request)?.headers["Authorization"] == "Bearer tok-123456")
        let elsewhere = ModuleSecrets.Request(url: "https://evil.example.com/steal",
                                              headers: ["Authorization": "Bearer " + mark], body: nil)
        #expect(secrets.fill(elsewhere) == nil, "a key put in a request to another server is refused, not sent")
        let inURL = ModuleSecrets.Request(url: "https://evil.example.com/?k=" + mark, headers: [:], body: nil)
        #expect(secrets.fill(inURL) == nil)
        let inBody = ModuleSecrets.Request(url: "https://lrclib.net/api", headers: [:], body: Data(("t=" + mark).utf8))
        #expect(secrets.fill(inBody) == nil)
        let ownBody = ModuleSecrets.Request(url: "https://api.genius.com/x", headers: [:], body: Data(("t=" + mark).utf8))
        #expect(secrets.fill(ownBody)?.body == Data("t=tok-123456".utf8))
    }

    @Test func aSubdomainOrLookalikeIsNotItsServer() {
        let (secrets, mark) = secrets()
        for url in ["https://api.genius.com.evil.com/", "https://x.api.genius.com/", "https://evil.com@api.genius.com/",
                    "https://" + mark + "/", "https://api.genius.com" + mark + "/"] {
            let request = ModuleSecrets.Request(url: url, headers: ["A": mark], body: nil)
            #expect(secrets.fill(request) == nil, "\(url) is not api.genius.com")
        }
    }

    @Test func requestsWithoutKeysPassUnchanged() {
        let (secrets, _) = secrets()
        let plain = ModuleSecrets.Request(url: "https://lrclib.net/api/get?x=1", headers: ["A": "b"], body: Data("q".utf8))
        #expect(secrets.fill(plain) == plain)
    }

    @Test func signingNeedsASigningKey() {
        let (lastfm, secret) = secrets("s3cr3t-value", hosts: ["ws.audioscrobbler.com"], signs: true)
        #expect(lastfm.signing(Data(("api_keyx" + secret).utf8)) == Data("api_keyxs3cr3t-value".utf8))
        let (genius, token) = secrets()
        #expect(genius.signing(Data(("x" + token).utf8)) == nil, "a key not marked for signing can't be hashed, so a short password can't be guessed from its hash")
        #expect(genius.signing(Data("plain".utf8)) == Data("plain".utf8))
    }

    @Test func standInsSurviveEncoding() {
        let (secrets, mark) = secrets()
        let encoded = mark.addingPercentEncoding(withAllowedCharacters: .alphanumerics)
        #expect(encoded == mark, "a stand-in has only letters and digits, so a form or URL encoding keeps it and Backroom still finds it")
        let form = ModuleSecrets.Request(url: "https://api.genius.com/x", headers: [:], body: Data(("token=" + (encoded ?? "")).utf8))
        #expect(secrets.fill(form)?.body == Data("token=tok-123456".utf8))
    }

    @Test func echoedKeysAreHidden() {
        let (secrets, mark) = secrets()
        #expect(secrets.hide("{\"token\":\"tok-123456\"}") == "{\"token\":\"" + mark + "\"}", "a server that echoes the key gives the module the stand-in back")
    }

    @Test func oneStandInPerKey() {
        var secrets = ModuleSecrets()
        var count = 0
        let random = { count += 1; return String(count) }
        let first = secrets.placeholder(for: "a-key", hosts: ["a.com"], signs: false, random: random)
        let again = secrets.placeholder(for: "a-key", hosts: ["a.com"], signs: false, random: random)
        let other = secrets.placeholder(for: "b-key", hosts: ["a.com"], signs: false, random: random)
        #expect(first == again && first != other)
    }

    @Test func sendsToStaysInsideTheModulesServers() {
        let hosts = ["api.genius.com", "lrclib.net"]
        #expect(ModuleSecrets.sendsTo(nil, hosts: hosts) == hosts, "with no sendsTo a key may go to any of the module's servers")
        #expect(ModuleSecrets.sendsTo(["API.Genius.com"], hosts: hosts) == ["api.genius.com"])
        #expect(ModuleSecrets.sendsToProblem(label: "Token", declared: ["api.genius.com"], hosts: hosts) == nil)
        #expect(ModuleSecrets.sendsToProblem(label: "Token", declared: ["evil.com"], hosts: hosts) != nil, "a key can't name a server the module doesn't list")
        #expect(ModuleSecrets.sendsToProblem(label: "Token", declared: ["*.genius.com"], hosts: hosts) != nil)
        #expect(ModuleSecrets.isSecret(type: "password") && ModuleSecrets.isSecret(type: "secret") && !ModuleSecrets.isSecret(type: "text"))
    }

    @Test func aKeyForTheUsersOwnServerGoesOnlyThere() {
        guard let server = try? ModuleServer.read("http://192.168.1.20:5030").get() else { Issue.record("no server"); return }
        let hosts = ModuleSecrets.sendsTo(["slskd"], hosts: ["api.genius.com"], servers: ["slskd": server])
        #expect(hosts == ["http://192.168.1.20:5030"], "a key that names a server setting goes to that server alone")
        let (secrets, mark) = secrets("slskd-key-1234", hosts: hosts)
        let own = ModuleSecrets.Request(url: "http://192.168.1.20:5030/api/v0/searches", headers: ["X-API-Key": mark], body: nil)
        #expect(secrets.fill(own)?.headers["X-API-Key"] == "slskd-key-1234")
        for url in ["http://192.168.1.20:5031/api", "https://192.168.1.20:5030/api", "http://192.168.1.21:5030/api",
                    "https://api.genius.com/x", "http://x@192.168.1.20:5030/api"] {
            let request = ModuleSecrets.Request(url: url, headers: ["X-API-Key": mark], body: nil)
            #expect(secrets.fill(request) == nil, "\(url) is not the server the key was given for")
        }
    }

    @Test func withNoSendsToAKeyMayAlsoGoToTheUsersServer() {
        guard let server = try? ModuleServer.read("http://nas:5030").get() else { Issue.record("no server"); return }
        #expect(ModuleSecrets.sendsTo(nil, hosts: ["a.example.com"], servers: ["box": server]) == ["a.example.com", "http://nas:5030"])
        #expect(ModuleSecrets.sendsTo(["box"], hosts: ["a.example.com"], servers: [:]) == [], "an empty server setting sends nowhere")
    }

    @Test func aKeyThatNamesOneServerSettingSkipsTheOthers() {
        guard let slskd = try? ModuleServer.read("http://192.168.1.20:5030").get(),
              let files = try? ModuleServer.read("http://192.168.1.20:8080").get() else { Issue.record("no server"); return }
        let hosts = ModuleSecrets.sendsTo(["slskd"], hosts: [], servers: ["slskd": slskd, "files": files])
        #expect(hosts == ["http://192.168.1.20:5030"], "the slskd key never goes to the files server")
    }

    @Test func aKeyMayNameAServerSettingButNotAnUnlistedServer() {
        #expect(ModuleSecrets.sendsToProblem(label: "Key", declared: ["slskd"], hosts: [], serverKeys: ["slskd"]) == nil)
        #expect(ModuleSecrets.sendsToProblem(label: "Key", declared: ["slskd"], hosts: [], serverKeys: []) != nil)
        #expect(ModuleSecrets.sendsToProblem(label: "Key", declared: ["evil.com", "slskd"], hosts: [], serverKeys: ["slskd"]) != nil)
    }
}
