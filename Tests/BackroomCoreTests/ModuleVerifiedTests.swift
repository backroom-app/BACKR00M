import Foundation
import Testing
@testable import BackroomCore

struct ModuleVerifiedTests {
    @Test func ourModulesOnTheirMainBranchAreMadeByBackroom() {
        #expect(ModuleHostConsent.verified("https://raw.githubusercontent.com/backroom-app/streaming/main/youtubeMusicDirect.js"))
        #expect(ModuleHostConsent.verified("https://raw.githubusercontent.com/backroom-app/lyrics/main/lyrics.js"))
        #expect(ModuleHostConsent.verified("https://raw.githubusercontent.com/backroom-app/web-catalog/refs/heads/main/web.js"))
    }

    @Test func anAddressThatOnlyStartsLikeOursIsUnverified() {
        for address in [
            "https://raw.githubusercontent.com/backroom-app/../evil/repo/main/x.js",
            "https://raw.githubusercontent.com/backroom-app/%2e%2e/evil/repo/main/x.js",
            "https://raw.githubusercontent.com/backroom-app/streaming/main/../../../evil/repo/main/x.js",
            "https://raw.githubusercontent.com/backroom-app/streaming/main/./x.js",
            "https://raw.githubusercontent.com/backroom-app/streaming/0123456789abcdef0123456789abcdef01234567/x.js",
            "https://raw.githubusercontent.com/backroom-app/streaming/refs/pull/7/head/x.js",
            "https://raw.githubusercontent.com/backroom-app/streaming/some-branch/x.js",
            "https://raw.githubusercontent.com/backroom-app/streaming/main/",
            "https://raw.githubusercontent.com/backroom-app/streaming/main/x.js?token=1",
            "https://user@raw.githubusercontent.com/backroom-app/streaming/main/x.js",
            "https://raw.githubusercontent.com:8443/backroom-app/streaming/main/x.js",
            "https://raw.githubusercontent.com/backroom-app//streaming/main/x.js",
        ] {
            #expect(!ModuleHostConsent.verified(address), "\(address): a fork commit, another branch or a path trick is not Backroom's module")
        }
    }
}
