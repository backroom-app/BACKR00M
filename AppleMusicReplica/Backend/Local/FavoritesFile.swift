import Foundation

enum FavoritesFile {
    static let name = "Favorites.json"
    private static let localPrefix = "local."
    private static let documentsPrefix = "Documents/"

    static func entry(forKey key: String) -> String {
        guard key.hasPrefix(localPrefix) else { return key }
        let path = String(key.dropFirst(localPrefix.count))
        return path.hasPrefix(documentsPrefix) ? String(path.dropFirst(documentsPrefix.count)) : path
    }

    static func key(forEntry entry: String) -> String {
        if entry.hasPrefix("/") { return localPrefix + entry }
        if streamedPrefixes.contains(where: entry.hasPrefix) { return entry }
        return localPrefix + documentsPrefix + entry
    }

    static let streamedPrefixes = ["module.", "catalog.", "create.", "tracker.", "manual."]

    static func encode(keys: Set<String>) -> Data {
        let entries = keys.map(entry(forKey:)).sorted()
        return (try? JSONSerialization.data(withJSONObject: entries, options: [.prettyPrinted, .withoutEscapingSlashes])) ?? Data("[]".utf8)
    }

    static func decode(_ data: Data) -> Set<String>? {
        guard let entries = (try? JSONSerialization.jsonObject(with: data)) as? [String] else { return nil }
        return Set(entries.map(key(forEntry:)))
    }
}
