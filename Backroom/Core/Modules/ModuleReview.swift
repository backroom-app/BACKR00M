import Foundation

struct ModuleReview: Equatable, Sendable {
    struct Previous: Equatable, Sendable {
        let url: String
        let hosts: [String]?
    }

    static let gets = "Gets what you search for and the songs it's asked about. Never your library, history, location, messages or Backroom account."

    static let longestLabel = 60

    static func shownName(_ name: String) -> String {
        name
    }

    static func shownAuthor(_ author: String?) -> String? {
        author
    }

    let verified: Bool
    let lines: [String]
    let changes: [String]

    static func of(sourceURL: String, hosts: [String], previous: Previous?) -> ModuleReview {
        let verified = ModuleHostConsent.verified(sourceURL)
        let who = verified ? "Made by Backroom." : "Unverified: Backroom didn't make or check this module."
        let changes = previous.map { changed(from: $0, to: hosts, sourceURL: sourceURL) } ?? []
        return ModuleReview(verified: verified, lines: [who, servers(hosts), gets] + changes, changes: changes)
    }

    private static func servers(_ hosts: [String]) -> String {
        hosts.isEmpty ? "Doesn't connect to any server." : "Talks to: \(ModuleHosts.talksTo(hosts))."
    }

    private static func changed(from previous: Previous, to hosts: [String], sourceURL: String) -> [String] {
        if previous.url != sourceURL {
            let host = URL(string: previous.url)?.host ?? "another address"
            return ["Replaces the copy installed from \(host), and starts with empty settings."]
        }
        guard let before = previous.hosts else { return [] }
        let added = hosts.filter { !before.contains($0) }.sorted()
        return added.isEmpty ? [] : ["New servers since you installed it: \(added.joined(separator: ", "))."]
    }
}
