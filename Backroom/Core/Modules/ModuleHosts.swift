import Foundation

enum ModuleHosts: Hashable, Sendable {
    case loading
    case any
    case only(Set<String>)

    static func declared(_ entries: [String]?) -> ModuleHosts {
        guard let entries else { return .any }
        return .only(Set(entries.compactMap(entry)))
    }

    func allows(_ url: URL) -> Bool {
        guard let scheme = url.scheme?.lowercased(), scheme == "https" || scheme == "http",
              let host = url.host.map(Self.plain), !host.isEmpty else { return false }
        switch self {
        case .loading: return false
        case .any: return true
        case .only(let listed):
            if listed.contains(host) { return true }
            return listed.contains { $0.hasPrefix("*.") && (host == $0.dropFirst(2) || host.hasSuffix($0.dropFirst(1))) }
        }
    }

    var isOpen: Bool { self == .any }

    var shown: [String] {
        guard case .only(let listed) = self else { return [] }
        return listed.sorted()
    }

    var talksTo: String {
        switch self {
        case .loading: "Not loaded yet"
        case .any: "Any server"
        case .only(let listed): listed.isEmpty ? "No servers" : shown.joined(separator: ", ")
        }
    }

    var installNote: String? {
        isOpen ? "It didn't list the servers it uses, so it can reach any server." : nil
    }

    private static func plain(_ host: String) -> String {
        var name = host.lowercased()
        while name.hasSuffix(".") { name.removeLast() }
        return name
    }

    private static func entry(_ raw: String) -> String? {
        let name = plain(raw.trimmingCharacters(in: .whitespaces))
        let domain = name.hasPrefix("*.") ? String(name.dropFirst(2)) : name
        let labels = domain.split(separator: ".", omittingEmptySubsequences: false)
        guard labels.count >= 2,
              labels.allSatisfy({ !$0.isEmpty && $0.unicodeScalars.allSatisfy { $0.isASCII && (CharacterSet.alphanumerics.contains($0) || $0 == "-") } })
        else { return nil }
        return name
    }
}
