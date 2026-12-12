import Foundation

enum CatalogRow {
    static func text(_ row: [String: Any], _ key: String) -> String? {
        guard let text = row[key] as? String, !text.isEmpty else { return nil }
        return text
    }

    static func number(_ row: [String: Any], _ key: String) -> Int? {
        if let number = row[key] as? Int { return number }
        if let number = row[key] as? Double { return Int(exactly: number) }
        if let text = row[key] as? String { return Int(text) }
        return nil
    }

    static func appIcon(_ row: [String: Any]) -> (id: String, art: String)? {
        guard let id = number(row, "trackId"), let art = text(row, "artworkUrl512") ?? text(row, "artworkUrl100") else { return nil }
        return (String(id), art)
    }
}
