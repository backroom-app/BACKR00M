import Foundation
import Testing
@testable import BackroomCore

struct CommunityModulesTests {
    private func reply(_ items: [[String: Any]]) -> Data {
        (try? JSONSerialization.data(withJSONObject: ["total_count": items.count, "items": items])) ?? Data()
    }

    private func repo(_ fullName: String, branch: String = "main", stars: Int = 3, extra: [String: Any] = [:]) -> [String: Any] {
        var item: [String: Any] = [
            "full_name": fullName, "name": String(fullName.split(separator: "/").last ?? ""),
            "default_branch": branch, "stargazers_count": stars, "description": "  Lyrics from somewhere  ",
            "owner": ["login": String(fullName.split(separator: "/").first ?? "")],
        ]
        item.merge(extra) { $1 }
        return item
    }

    @Test func searchesTheTopic() {
        let url = CommunityModules.searchURL
        #expect(url.host == "api.github.com" && url.path == "/search/repositories")
        #expect(url.absoluteString.contains("q=topic:backroom-module"))
        #expect(!url.absoluteString.contains("+"), "a plus would be read as a space")
    }

    @Test func readsReposIntoInstallAddresses() throws {
        let body = reply([repo("maya/lyrics-mod", branch: "trunk", stars: 9)])
        let answer = CommunityModules.answer(status: 200, header: { _ in nil }, body: body, now: Date())
        guard case .found(let entries) = answer else { Issue.record("expected modules, got \(answer)"); return }
        let entry = try #require(entries.first)
        #expect(entry.moduleURL.absoluteString == "https://raw.githubusercontent.com/maya/lyrics-mod/trunk/module.js")
        #expect(entry.repoURL.absoluteString == "https://github.com/maya/lyrics-mod")
        #expect(entry.owner == "maya" && entry.name == "lyrics-mod" && entry.stars == 9)
        #expect(entry.description == "Lyrics from somewhere")
    }

    @Test func skipsReposThatCannotBeInstalled() {
        let body = reply([
            repo("a/archived", extra: ["archived": true]),
            repo("b/private", extra: ["private": true]),
            repo("c/disabled", extra: ["disabled": true]),
            repo("../evil"),
            repo("d/ok", branch: "../../x"),
            repo("e/odd name"),
            repo("f/fine"),
            repo("F/FINE"),
        ])
        let entries = CommunityModules.entries(from: body) ?? []
        #expect(entries.map(\.fullName) == ["f/fine"], "archived, private, disabled, unsafe names and doubles are left out")
        #expect(CommunityModules.entries(from: Data("nope".utf8)) == nil)
    }

    @Test func rateLimitsWaitInsteadOfFailing() {
        let now = Date(timeIntervalSince1970: 1_000)
        let limited = CommunityModules.answer(status: 403, header: { ["x-ratelimit-remaining": "0", "x-ratelimit-reset": "1300"][$0] },
                                              body: Data(), now: now)
        #expect(limited == .limited(until: Date(timeIntervalSince1970: 1_300)))
        let retry = CommunityModules.answer(status: 429, header: { ["retry-after": "60"][$0] }, body: Data(), now: now)
        #expect(retry == .limited(until: now.addingTimeInterval(60)))
        #expect(CommunityModules.answer(status: 403, header: { _ in "12" }, body: Data(), now: now) == .failed,
                "a 403 with requests left is not a rate limit")
        #expect(CommunityModules.answer(status: 500, header: { _ in nil }, body: reply([]), now: now) == .failed)
        #expect(CommunityModules.waitText(until: now.addingTimeInterval(300), now: now).hasSuffix("in 5 minutes."))
        #expect(CommunityModules.waitText(until: nil, now: now).hasSuffix("in a minute."))
    }

    @Test func installedModulesDropOut() {
        let entries = CommunityModules.entries(from: reply([repo("a/one"), repo("b/two")])) ?? []
        let left = CommunityModules.notInstalled(entries, installed: [URL(string: "https://raw.githubusercontent.com/A/One/main/module.js")!])
        #expect(left.map(\.fullName) == ["b/two"])
    }
}
