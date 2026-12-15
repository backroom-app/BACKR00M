import Foundation

struct ModuleReview: Equatable, Sendable {
    struct Previous: Equatable, Sendable {
        let url: String
        let hosts: ModuleHosts?
    }

    static let ourAddress = "https://raw.githubusercontent.com/backroom-app/"
    static let gets = "Gets what you search for and the songs it's asked about. Never your library, history, location, messages or Backroom account."

    let verified: Bool
    let lines: [String]
    let changes: [String]

    static func of(sourceURL: String, hosts: ModuleHosts, previous: Previous?) -> ModuleReview {
        let verified = sourceURL.hasPrefix(ourAddress)
        let who = verified ? "Made by Backroom." : "Unverified: Backroom didn't make or check this module."
        let changes = previous.map { changed(from: $0, to: hosts, sourceURL: sourceURL) } ?? []
        return ModuleReview(verified: verified, lines: [who, servers(hosts), gets] + changes, changes: changes)
    }

    private static func servers(_ hosts: ModuleHosts) -> String {
        switch hosts {
        case .loading, .any: "Can reach any server on the internet."
        case .only(let listed) where listed.isEmpty: "Doesn't connect to any server."
        case .only: "Talks to: \(hosts.talksTo)."
        }
    }

    private static func changed(from previous: Previous, to hosts: ModuleHosts, sourceURL: String) -> [String] {
        if previous.url != sourceURL {
            let host = URL(string: previous.url)?.host ?? "another address"
            return ["Replaces the copy installed from \(host), and starts with empty settings."]
        }
        switch (previous.hosts, hosts) {
        case (.only, .any):
            return ["It used to list its servers. This version can reach any server."]
        case (.only(let before), .only(let now)):
            let added = now.subtracting(before).sorted()
            return added.isEmpty ? [] : ["New servers since you installed it: \(added.joined(separator: ", "))."]
        default:
            return []
        }
    }
}
