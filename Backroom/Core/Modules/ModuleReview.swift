import Foundation

struct ModuleReview: Equatable, Sendable {
    struct Previous: Equatable, Sendable {
        let url: String
        let hosts: [String]?
    }

    static let gets = "Gets what you search for and the songs it's asked about. Never your library, history, location, messages or Backroom account."

    static let longestLabel = 60

    static func shownName(_ name: String) -> String {
        let line = oneLine(name)
        return line.isEmpty ? "this module" : line
    }

    static func shownAuthor(_ author: String?) -> String? {
        guard let author else { return nil }
        let line = oneLine(author)
        return line.isEmpty ? nil : "Author it names: \(line)"
    }

    private static func oneLine(_ text: String) -> String {
        let kept = text.unicodeScalars.map { scalar -> String in
            if CharacterSet.whitespacesAndNewlines.contains(scalar) { return " " }
            if CharacterSet.controlCharacters.contains(scalar) || scalar.properties.generalCategory == .format { return "" }
            return String(scalar)
        }.joined()
        let words = kept.split(separator: " ").joined(separator: " ")
        return String(words.prefix(longestLabel))
    }

    let verified: Bool
    let lines: [String]
    let changes: [String]

    static let ownServer = "Also talks to the server you type into its settings, and no other."

    static func of(sourceURL: String, hosts: [String], previous: Previous?, asksForServer: Bool = false) -> ModuleReview {
        let verified = ModuleHostConsent.verified(sourceURL)
        let who = verified ? "Made by Backroom." : "Unverified: Backroom didn't make or check this module."
        let changes = previous.map { changed(from: $0, to: hosts, sourceURL: sourceURL) } ?? []
        let own = asksForServer ? [ownServer] : []
        return ModuleReview(verified: verified, lines: [who, servers(hosts, own: asksForServer)] + own + [gets] + changes, changes: changes)
    }

    private static func servers(_ hosts: [String], own: Bool) -> String {
        if hosts.isEmpty { return own ? "Talks to no server of its own." : "Doesn't connect to any server." }
        return "Talks to: \(ModuleHosts.talksTo(hosts))."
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
