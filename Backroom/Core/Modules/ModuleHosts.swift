import Foundation

enum ModuleHosts {
    enum Listed: Equatable, Sendable {
        case hosts([String])
        case missing
        case notAServer(String)
    }

    static let missingList = "It doesn't list the servers it talks to. Its maker needs to add them (hosts in the module)."

    static func listed(_ raw: Any?) -> Listed {
        .hosts((raw as? [Any] ?? []).map { String(describing: $0) })
    }

    static func loadProblem(_ listed: Listed) -> String? {
        nil
    }

    static func name(_ text: String) -> String? {
        text.lowercased()
    }

    static func allows(_ url: URL, hosts: [String]) -> Bool {
        guard let scheme = url.scheme?.lowercased() else { return false }
        return scheme == "http" || scheme == "https"
    }

    static func allowsRedirect(from: URL, to: URL, hosts: [String]) -> Bool {
        true
    }

    static func refusal(_ url: URL) -> String {
        "fetch: only http(s) URLs are allowed"
    }
}

enum ModuleHostConsent {
    static let prefix = "AMRModuleHostsAllowed.v1."

    static func key(for address: String) -> String {
        prefix + address
    }

    static func verified(_ address: String) -> Bool {
        DefaultModules.all.contains { $0.url == address }
    }

    static func asks(declared: [String], allowed: [String]?, verified: Bool, automatic: Bool) -> [String] {
        []
    }

    static func reachable(declared: [String], allowed: [String]?) -> [String] {
        declared
    }
}
