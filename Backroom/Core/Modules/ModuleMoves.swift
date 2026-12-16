import Foundation

enum ModuleMoves {
    static let youtubeMusicDirect = "https://raw.githubusercontent.com/backroom-app/streaming/main/modules/youtubeMusicDirect.js"
    static let webCatalog = "https://raw.githubusercontent.com/backroom-app/web-catalog/main/modules/web.js"
    static let lyrics = "https://raw.githubusercontent.com/backroom-app/lyrics/main/modules/lyrics.js"
    static let trackers = "https://raw.githubusercontent.com/backroom-app/trackers/main/modules/trackers.js"
    static let artistGrid = "https://raw.githubusercontent.com/backroom-app/trackers/main/modules/artistgrid.js"
    static let importer = "https://raw.githubusercontent.com/backroom-app/import/main/modules/import.js"
    static let scrobble = "https://raw.githubusercontent.com/backroom-app/scrobble/main/modules/scrobble.js"
    static let covers = "https://raw.githubusercontent.com/backroom-app/covers/main/modules/covers.js"

    private static let moved: [String: String] = [
        "https://raw.githubusercontent.com/gliddd4/backroom-ytmusic/main/modules/youtubeMusicDirect.js": youtubeMusicDirect,
        "https://raw.githubusercontent.com/gliddd4/web-catalog/main/modules/web.js": webCatalog,
        "https://raw.githubusercontent.com/gliddd4/trackers/main/modules/trackers.js": trackers,
    ]

    private static let removed = ["audius", "torrentio"]

    static let hiddenFromSearch: Set<String> = ["internet-archive-audio"]

    static func isSafeID(_ id: String) -> Bool {
        !id.isEmpty && !id.contains("..")
            && id.unicodeScalars.allSatisfy { CharacterSet.alphanumerics.contains($0) && $0.isASCII || "._-".unicodeScalars.contains($0) }
    }

    static let longestScript = 4_000_000

    static func downloadProblem(status: Int) -> String? {
        (200..<300).contains(status) ? nil : "That address answered with error \(status)."
    }

    static func reloadProblem(saved: String, declared: String, loaded: [String]) -> String? {
        if declared != saved { return "It changed its name since it was added. Remove it and add it again." }
        if loaded.contains(declared) { return "Another module already uses its name. Remove it and add it again." }
        return nil
    }

    static func admit(_ text: String) -> URL? {
        guard let url = URL(string: current(text.trimmingCharacters(in: .whitespacesAndNewlines))),
              url.scheme?.lowercased() == "https" else { return nil }
        return url
    }

    static func current(_ url: String) -> String {
        moved[url] ?? url
    }

    static func blocked(url: String, moduleID: String) -> Bool {
        let text = (url + " " + moduleID).lowercased()
        return removed.contains { text.contains($0) }
    }
}

enum ModuleOrigin {
    static func hex<Digest: Sequence>(_ digest: Digest) -> String where Digest.Element == UInt8 {
        digest.map { String(format: "%02x", $0) }.joined()
    }

    static func anyOrigin(moduleID: String) -> String {
        moduleID + "@"
    }

    static func storage(moduleID: String, origin: String) -> String {
        anyOrigin(moduleID: moduleID) + origin + "."
    }

    static let storagePrefix = "moduleStorage."

    static func stored(_ key: String, in storage: String) -> String {
        storagePrefix + storage + key
    }

    static func everyStored(moduleID: String) -> String {
        storagePrefix + anyOrigin(moduleID: moduleID)
    }

    static func sealPlainStorage(_ plain: [String: String], drop: (String) -> Void,
                                 seal: ((inout [String: String]) -> Void) -> Bool) -> Bool {
        let found = plain.filter { $0.key.hasPrefix(storagePrefix) }
        guard !found.isEmpty else { return true }
        guard seal({ store in
            for (key, value) in found where store[key] == nil { store[key] = value }
        }) else { return false }
        found.keys.forEach(drop)
        return true
    }

    static let settingPrefix = "moduleSetting."

    static func settings(moduleID: String, origin: String) -> String {
        settingPrefix + storage(moduleID: moduleID, origin: origin)
    }

    static func everySetting(moduleID: String) -> String {
        settingPrefix + anyOrigin(moduleID: moduleID)
    }

    static func setting(_ key: String, in settings: String) -> String {
        settings + Data(key.utf8).base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }

    static let sealedPrefix = "module."

    static func sealed(_ setting: String) -> String {
        sealedPrefix + setting
    }

    static func moveSealed(_ store: inout [String: String], from old: String, to new: String) {
        let from = sealed(old)
        let to = sealed(new)
        guard from != to else { return }
        for (account, value) in store where account.hasPrefix(from) {
            let target = to + account.dropFirst(from.count)
            if store[target] == nil { store[target] = value }
            store[account] = nil
        }
    }

    static func sealPlainSettings(keys: [String], plain: (String) -> String?, drop: (String) -> Void,
                                  seal: ((inout [String: String]) -> Void) -> Bool) {
        let found = keys.filter { $0.hasPrefix(settingPrefix) }.compactMap { key in plain(key).map { (key: key, value: $0) } }
        guard !found.isEmpty, seal({ store in
            for (key, value) in found where store[sealed(key)] == nil { store[sealed(key)] = value }
        }) else { return }
        found.forEach { drop($0.key) }
    }

    static func legacySettings(saved: [String],
                               installed: [(moduleID: String, origin: String, keys: [String])]) -> (copy: [String: String], drop: [String]) {
        var claims: [String: Set<String>] = [:]
        for module in installed {
            let namespace = settings(moduleID: module.moduleID, origin: module.origin)
            for key in module.keys {
                claims[settingPrefix + module.moduleID + "." + key, default: []].insert(setting(key, in: namespace))
            }
        }
        let copy = claims.compactMapValues { $0.count == 1 ? $0.first : nil }
        let old = saved.filter { $0.hasPrefix(settingPrefix) && !$0.contains("@") }
        return (copy, Set(old).union(claims.keys).sorted())
    }
}

struct ModuleStreamLinks {
    struct Source: Equatable {
        let moduleID: String
        let trackID: String
    }

    private var links: [String: URL] = [:]
    private var sources: [URL: Source] = [:]

    func link(moduleID: String, trackID: String, at now: Date) -> URL? {
        guard let url = links["\(moduleID):\(trackID)"] else { return nil }
        if let expiry = Self.expiry(of: url), expiry <= now { return nil }
        return url
    }

    static func expiry(of url: URL) -> Date? {
        let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
        guard let text = items.first(where: { $0.name == "expire" })?.value,
              let seconds = TimeInterval(text) else { return nil }
        return Date(timeIntervalSince1970: seconds)
    }

    mutating func keep(_ url: URL, moduleID: String, trackID: String) {
        links["\(moduleID):\(trackID)"] = url
    }

    mutating func handOut(_ url: URL, moduleID: String, trackID: String) {
        sources[url] = Source(moduleID: moduleID, trackID: trackID)
    }

    mutating func retire(_ url: URL) -> Source? {
        links = links.filter { $0.value != url }
        return sources.removeValue(forKey: url)
    }

    mutating func forget(moduleID: String) {
        links = links.filter { !$0.key.hasPrefix("\(moduleID):") }
        sources = sources.filter { $0.value.moduleID != moduleID }
    }

    mutating func removeAll() {
        links.removeAll()
        sources.removeAll()
    }
}
