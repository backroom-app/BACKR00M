import Foundation

struct ModuleServer: Hashable, Sendable {
    enum Problem: Error, Equatable, Sendable {
        case empty, notAnAddress, hasLogin, notWeb, plainOffLocal, hasQuery

        var text: String {
            switch self {
            case .empty: "Type the address of your server."
            case .notAnAddress: "That isn't a server address, like 192.168.1.20:5030 or music.example.com."
            case .hasLogin: "Leave the name and password out of the address. Put a key in its own setting."
            case .notWeb: "The address must start with http:// or https://."
            case .plainOffLocal: "Plain http:// works only on your home network. Use https:// for this server."
            case .hasQuery: "Leave out everything after a ? or #."
            }
        }
    }

    static let serverType = "server"

    let scheme: String
    let host: String
    let port: Int
    let path: String

    var origin: String { "\(scheme)://\(host):\(port)" }
    var address: String { origin + path }
    var isLocal: Bool { Self.isLocal(host: host) }

    static func isServer(type: String) -> Bool {
        type == serverType
    }

    static func read(_ text: String) -> Result<ModuleServer, Problem> {
        let typed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !typed.isEmpty else { return .failure(.empty) }
        guard !typed.unicodeScalars.contains(where: { CharacterSet.whitespacesAndNewlines.contains($0) }) else {
            return .failure(.notAnAddress)
        }
        let full: String
        if let mark = typed.range(of: "://") {
            let scheme = typed[..<mark.lowerBound].lowercased()
            guard scheme == "http" || scheme == "https" else { return .failure(.notWeb) }
            full = typed
        } else {
            guard let guess = URLComponents(string: "http://" + typed)?.percentEncodedHost.map(plainHost) else {
                return .failure(.notAnAddress)
            }
            full = (isLocal(host: guess) ? "http://" : "https://") + typed
        }
        guard let parts = URLComponents(string: full), let scheme = parts.scheme?.lowercased(),
              let raw = parts.percentEncodedHost else { return .failure(.notAnAddress) }
        guard parts.percentEncodedUser == nil, parts.percentEncodedPassword == nil else { return .failure(.hasLogin) }
        guard parts.percentEncodedQuery == nil, parts.percentEncodedFragment == nil else { return .failure(.hasQuery) }
        guard let host = hostName(raw) else { return .failure(.notAnAddress) }
        let port = parts.port ?? usualPort(scheme)
        guard (1...65_535).contains(port) else { return .failure(.notAnAddress) }
        guard scheme == "https" || isLocal(host: host) else { return .failure(.plainOffLocal) }
        var path = parts.percentEncodedPath
        while path.hasSuffix("/") { path.removeLast() }
        guard !path.split(separator: "/").contains(where: { $0 == "." || $0 == ".." }) else { return .failure(.notAnAddress) }
        return .success(ModuleServer(scheme: scheme, host: host, port: port, path: path))
    }

    static func origin(of url: URL) -> String? {
        guard let parts = URLComponents(url: url, resolvingAgainstBaseURL: false) else { return nil }
        return origin(of: parts)
    }

    static func origin(of parts: URLComponents) -> String? {
        guard let scheme = parts.scheme?.lowercased(), scheme == "http" || scheme == "https",
              parts.percentEncodedUser == nil, parts.percentEncodedPassword == nil,
              let raw = parts.percentEncodedHost, let host = hostName(raw) else { return nil }
        let port = parts.port ?? usualPort(scheme)
        return "\(scheme)://\(host):\(port)"
    }

    func holds(_ url: URL) -> Bool {
        Self.origin(of: url) == origin
    }

    static func isLocal(host: String) -> Bool {
        if let address = ipv4(host) {
            let (a, b) = (address[0], address[1])
            return a == 10 || a == 127 || (a == 172 && (16...31).contains(b)) || (a == 192 && b == 168)
                || (a == 169 && b == 254) || (a == 100 && (64...127).contains(b))
        }
        guard hostName(host) == host else { return false }
        return !host.contains(".") || host.hasSuffix(".local")
    }

    private static func usualPort(_ scheme: String) -> Int {
        scheme == "https" ? 443 : 80
    }

    private static func plainHost(_ raw: String) -> String {
        var host = raw.lowercased()
        if host.hasSuffix(".") { host.removeLast() }
        return host
    }

    static func hostName(_ raw: String) -> String? {
        guard !raw.contains("%"), !raw.contains(":"), !raw.contains("[") else { return nil }
        let host = plainHost(raw)
        guard !host.isEmpty, host.count <= 253 else { return nil }
        let labels = host.split(separator: ".", omittingEmptySubsequences: false)
        if labels.allSatisfy({ !$0.isEmpty && $0.allSatisfy(\.isASCII) && $0.allSatisfy(\.isNumber) }) {
            return ipv4(host) != nil ? host : nil
        }
        for label in labels {
            guard (1...63).contains(label.count), label.first != "-", label.last != "-",
                  label.unicodeScalars.allSatisfy({ nameLetters.contains($0) }) else { return nil }
        }
        guard let last = labels.last, last.unicodeScalars.contains(where: { letters.contains($0) }) else { return nil }
        return host
    }

    private static func ipv4(_ host: String) -> [Int]? {
        let parts = host.split(separator: ".", omittingEmptySubsequences: false)
        guard parts.count == 4 else { return nil }
        var numbers: [Int] = []
        for part in parts {
            guard (1...3).contains(part.count), part.allSatisfy({ $0.isASCII && $0.isNumber }),
                  part.count == 1 || part.first != "0", let number = Int(part), number <= 255 else { return nil }
            numbers.append(number)
        }
        return numbers
    }

    private static let letters = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyz")
    private static let nameLetters = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyz0123456789-")
}

struct ModuleServerHeaders: Sendable {
    static let refusedNames: Set = ["host", "range", "content-length", "connection", "transfer-encoding", "cookie"]

    private(set) var kept: [String: [String: String]] = [:]

    mutating func keep(_ headers: [String: String], for server: ModuleServer) {
        kept[server.origin] = headers.filter { !Self.refusedNames.contains($0.key.lowercased()) && !$0.value.isEmpty }
    }

    func headers(for url: URL) -> [String: String]? {
        ModuleServer.origin(of: url).flatMap { kept[$0] }
    }

    func holds(_ url: URL) -> Bool {
        headers(for: url) != nil
    }
}

struct ModuleWait: Sendable {
    static let longest: TimeInterval = 600
    static let usual: TimeInterval = 3
    static let shortestStep: TimeInterval = 1
    static let longestStep: TimeInterval = 30
    static let givenUp = "It's still getting the song ready. Try again in a few minutes."

    private(set) var waited: TimeInterval = 0

    mutating func next(asked: Double?) -> TimeInterval? {
        let step = asked.flatMap { $0.isFinite && $0 > 0 ? $0 : nil } ?? Self.usual
        let wait = min(max(step, Self.shortestStep), Self.longestStep)
        guard waited + wait <= Self.longest else { return nil }
        waited += wait
        return wait
    }
}
