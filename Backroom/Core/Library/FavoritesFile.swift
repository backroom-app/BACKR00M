import Foundation

enum FavoritesFile {
    static let name = "Favorites.json"
    private static let localPrefix = "local."
    private static let documentsPrefix = "Documents/"
    private static let streamedPrefixes = ["module.", "catalog.", "create.", "tracker.", "manual.", "artistgrid."]

    static func entry(forKey key: String) -> String {
        guard key.hasPrefix(localPrefix) else { return key }
        let path = String(key.dropFirst(localPrefix.count))
        if path.hasPrefix("/") { return path }
        guard path.hasPrefix(documentsPrefix) else { return "../" + path }
        let short = String(path.dropFirst(documentsPrefix.count))
        return streamedPrefixes.contains(where: short.hasPrefix) ? "./" + short : short
    }

    static func key(forEntry entry: String) -> String {
        if entry.hasPrefix("/") { return localPrefix + entry }
        if entry.hasPrefix("../") { return localPrefix + String(entry.dropFirst(3)) }
        if entry.hasPrefix("./") { return localPrefix + documentsPrefix + String(entry.dropFirst(2)) }
        if streamedPrefixes.contains(where: entry.hasPrefix) { return entry }
        return localPrefix + documentsPrefix + entry
    }

    static func encode(keys: Set<String>) throws -> Data {
        let entries = keys.map(entry(forKey:)).sorted()
        return try JSONSerialization.data(withJSONObject: entries, options: [.prettyPrinted, .withoutEscapingSlashes])
    }

    static func decode(_ data: Data) -> Set<String>? {
        guard let entries = (try? JSONSerialization.jsonObject(with: data)) as? [String] else { return nil }
        return Set(entries.map(key(forEntry:)))
    }
}
