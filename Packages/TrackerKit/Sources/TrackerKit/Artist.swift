import Foundation

// MARK: - Artist

/// An entry in the Tracker catalog (`artists.artistgrid.cx/artists.csv`).
public struct Artist: Codable, Sendable, Hashable, Identifiable {
    /// Display name (may include an `[Alt]` suffix for duplicate sheet names).
    public let name: String
    /// The original, un-suffixed name.
    public let baseName: String
    /// The tracker sheet id used by the tracker API (`/sh/{sheetId}/`).
    public let sheetId: String
    public let credit: String?
    /// 0 = No, 1 = Yes, 2 = Mostly.
    public let linksWork: Int
    /// 0 = No, 1 = Yes, 2 = Mostly.
    public let updated: Int
    /// Whether the sheet is starred ("best").
    public let isBest: Bool
    /// The tracker module that lists this artist and reads its tracker; nil for the catalog CSV.
    public let source: String?
    /// A picture the listing module gave for this artist.
    public let imageURL: String?

    public var id: String { source.map { "\(name)|\(sheetId)|\($0)" } ?? "\(name)|\(sheetId)" }
    public var isLinkWorking: Bool { linksWork == 1 }
    public var isUpdated: Bool { updated == 1 }

    /// Filename used by the assets CDN, e.g. `kanyewest.webp`.
    public var imageFilename: String { Artist.imageFilename(for: name) }

    public init(
        name: String,
        baseName: String? = nil,
        sheetId: String,
        credit: String? = nil,
        linksWork: Int = 0,
        updated: Int = 0,
        isBest: Bool = false,
        source: String? = nil,
        imageURL: String? = nil
    ) {
        self.name = name
        self.baseName = baseName ?? name
        self.sheetId = sheetId
        self.credit = credit
        self.linksWork = linksWork
        self.updated = updated
        self.isBest = isBest
        self.source = source
        self.imageURL = imageURL
    }

    /// `"Kanye West"` → `"kanyewest"`, `"A$AP Rocky"` → `"aaprocky"`.
    public static func imageFilename(for name: String) -> String {
        let allowed = name.lowercased().filter { $0.isASCII && ($0.isLetter || $0.isNumber) }
        return String(allowed) + ".webp"
    }
}

// MARK: - CSV

enum CSV {
    /// A small RFC-4180-ish row parser that mirrors the web app's `parseCSVRow`.
    static func parseRow(_ line: String) -> [String] {
        var fields: [String] = []
        var current = ""
        var inQuotes = false
        var iterator = Array(line)
        var index = 0
        while index < iterator.count {
            let character = iterator[index]
            if character == "\"" {
                if inQuotes, index + 1 < iterator.count, iterator[index + 1] == "\"" {
                    current.append("\"")
                    index += 1
                } else {
                    inQuotes.toggle()
                }
            } else if character == ",", !inQuotes {
                fields.append(current)
                current = ""
            } else {
                current.append(character)
            }
            index += 1
        }
        fields.append(current)
        return fields
    }

    static func parse(_ text: String) -> [[String]] {
        var rows: [[String]] = []
        var record = ""
        var inQuotes = false
        for character in text.replacingOccurrences(of: "\r\n", with: "\n").replacingOccurrences(of: "\r", with: "\n") {
            if character == "\"" { inQuotes.toggle() }
            if character == "\n", !inQuotes {
                rows.append(parseRow(record))
                record = ""
            } else {
                record.append(character)
            }
        }
        rows.append(parseRow(record))
        return rows
    }
}

// MARK: - Tracker id extraction

public enum TrackerID {
    /// Pulls a usable tracker id out of a sheet id, a Google Sheets URL, or a bare domain.
    public static func extract(from input: String) -> String? {
        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        if let match = firstMatch(trimmed, #"/spreadsheets/d/e/(2PACX-[a-zA-Z0-9_-]+)/"#) {
            return match
        }
        if let match = firstMatch(trimmed, #"/spreadsheets(?:/u/\d+)?/d/([a-zA-Z0-9_-]{20,})"#) {
            return match
        }
        let domain = #"^[a-zA-Z0-9][a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$"#
        if let url = URL(string: trimmed), let host = url.host,
           host.range(of: domain, options: .regularExpression) != nil {
            return host
        }
        if trimmed.range(of: domain, options: .regularExpression) != nil {
            return trimmed
        }
        let compact = trimmed.replacingOccurrences(of: ".", with: "")
        if compact.range(of: #"^[a-zA-Z0-9_-]+$"#, options: .regularExpression) != nil {
            return compact
        }
        return nil
    }
}

// MARK: - Regex helper

/// Returns the first capture group of `pattern` in `string`, or `nil`.
func firstMatch(_ string: String, _ pattern: String) -> String? {
    guard let regex = try? NSRegularExpression(pattern: pattern) else { return nil }
    let range = NSRange(string.startIndex..<string.endIndex, in: string)
    guard let match = regex.firstMatch(in: string, range: range),
          match.numberOfRanges > 1,
          let capture = Range(match.range(at: 1), in: string) else {
        return nil
    }
    return String(string[capture])
}
