import Foundation

enum ModuleHosts {
    enum Listed: Equatable, Sendable {
        case hosts([String])
        case missing
        case notAServer(String)
    }

    static let missingList = "It doesn't list the servers it talks to. Its maker needs to add them (hosts in the module)."

    static func listed(_ raw: Any?) -> Listed {
        guard let raw else { return .missing }
        guard let entries = raw as? [Any] else { return .notAServer(String(describing: raw)) }
        var hosts: [String] = []
        for entry in entries {
            guard let text = entry as? String, let host = name(text) else { return .notAServer(String(describing: entry)) }
            if !hosts.contains(host) { hosts.append(host) }
        }
        return .hosts(hosts)
    }

    static func loadProblem(_ listed: Listed) -> String? {
        switch listed {
        case .hosts: nil
        case .missing: missingList
        case .notAServer(let entry): "Its server list has \"\(entry)\", which isn't a server name like api.example.com."
        }
    }

    static func name(_ text: String) -> String? {
        var host = text.lowercased()
        if host.hasSuffix(".") { host.removeLast() }
        guard !host.isEmpty, host.count <= 253 else { return nil }
        let labels = host.split(separator: ".", omittingEmptySubsequences: false)
        guard labels.count >= 2 else { return nil }
        for label in labels {
            guard (1...63).contains(label.count), label.first != "-", label.last != "-",
                  label.unicodeScalars.allSatisfy({ allowed.contains($0) }) else { return nil }
        }
        guard let last = labels.last, last.unicodeScalars.contains(where: { letters.contains($0) }) else { return nil }
        return host
    }

    static func allows(_ url: URL, hosts: [String]) -> Bool {
        guard let parts = URLComponents(url: url, resolvingAgainstBaseURL: false),
              let scheme = parts.scheme?.lowercased(), let usual = usualPort[scheme],
              parts.user == nil, parts.password == nil,
              let raw = parts.percentEncodedHost, !raw.contains("%"),
              let host = name(raw) else { return false }
        if let port = parts.port, port != usual { return false }
        return hosts.compactMap(name).contains(host)
    }

    static func handsBack(_ url: URL, hosts: [String]) -> Bool {
        guard let host = url.host.flatMap(name), allows(url, hosts: [host]) else { return false }
        return hosts.compactMap(name).contains { host == $0 || host.hasSuffix("." + $0) }
    }

    static func allowsRedirect(from: URL, to: URL, hosts: [String]) -> Bool {
        allows(to, hosts: hosts)
    }

    static func allows(_ url: URL, hosts: [String], servers: [ModuleServer]) -> Bool {
        allows(url, hosts: hosts) || servers.contains { $0.holds(url) }
    }

    static func handsBack(_ url: URL, hosts: [String], servers: [ModuleServer]) -> Bool {
        handsBack(url, hosts: hosts) || servers.contains { $0.holds(url) }
    }

    static func allowsRedirect(from: URL, to: URL, hosts: [String], servers: [ModuleServer]) -> Bool {
        allows(to, hosts: hosts, servers: servers)
    }

    static func talksTo(_ hosts: [String]) -> String {
        hosts.isEmpty ? "No servers" : hosts.sorted().joined(separator: ", ")
    }

    static func passes(_ address: URL, hosts: [String]) -> URL? {
        allows(address, hosts: hosts) ? address : nil
    }

    static func scrubbed(_ value: Any?, hosts: [String]) -> Any? {
        switch value {
        case let text as String:
            guard looksLikeAddress(text) else { return text }
            guard let url = URL(string: text.trimmingCharacters(in: .whitespacesAndNewlines)), allows(url, hosts: hosts) else { return "" }
            return text
        case let list as [Any]:
            return list.map { scrubbed($0, hosts: hosts) ?? NSNull() }
        case let fields as [String: Any]:
            return fields.mapValues { scrubbed($0, hosts: hosts) ?? NSNull() }
        default:
            return value
        }
    }

    private static func looksLikeAddress(_ text: String) -> Bool {
        let start = text.trimmingCharacters(in: .whitespacesAndNewlines).prefix(8).lowercased()
        return start.hasPrefix("http://") || start.hasPrefix("https://") || start.hasPrefix("//")
    }

    static func refusal(_ url: URL) -> String {
        "fetch: \(url.host ?? url.absoluteString) isn't one of this module's servers"
    }

    private static let usualPort = ["https": 443]
    private static let letters = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyz")
    private static let allowed = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyz0123456789-")
}

enum ModuleHostConsent {
    static let prefix = "AMRModuleHostsAllowed.v1."
    static let ourAddress = "https://raw.githubusercontent.com/backroom-app/"

    static func key(for address: String) -> String {
        prefix + address
    }

    static func verified(_ address: String) -> Bool {
        guard address.hasPrefix(ourAddress), !address.contains("%"),
              let parts = URLComponents(string: address), parts.scheme == "https",
              parts.host == "raw.githubusercontent.com", parts.port == nil,
              [parts.user, parts.password, parts.query, parts.fragment].allSatisfy({ $0 == nil })
        else { return false }
        var path = parts.path.split(separator: "/", omittingEmptySubsequences: false).dropFirst().map(String.init)
        guard path.count >= 4, path[0] == "backroom-app",
              path.allSatisfy({ !$0.isEmpty && $0 != "." && $0 != ".." }) else { return false }
        path.removeFirst(2)
        if path.starts(with: ["refs", "heads"]) { path.removeFirst(2) }
        return path.count >= 2 && path[0] == "main"
    }

    static func asks(declared: [String], allowed: [String]?, verified: Bool, automatic: Bool) -> [String] {
        if verified, automatic, allowed == nil { return [] }
        let known = allowed ?? []
        return declared.filter { !known.contains($0) }
    }

    static func reviews(asks: [String], codeChanged: Bool, verified: Bool) -> Bool {
        !asks.isEmpty || (codeChanged && !verified)
    }

    static func reachable(declared: [String], allowed: [String]?) -> [String] {
        let known = allowed ?? []
        return declared.filter { known.contains($0) }
    }
}
