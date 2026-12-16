import Foundation

enum Changelog {
    static let unreleased = "Unreleased"

    struct Line: Equatable, Identifiable {
        let version: String
        let area: String
        let key: String
        let plan: Bool
        let text: String
        var id: String { version + "\t" + key + "\t" + text }
    }

    struct Area: Equatable, Identifiable {
        let name: String
        let lines: [Line]
        var id: String { name }
    }

    struct Release: Equatable, Identifiable {
        let version: String
        let areas: [Area]
        var id: String { version }
        var title: String { version == Changelog.unreleased ? "This Build" : "Backroom \(version)" }
    }

    static func releases() -> [Release] {
        guard let url = Bundle.main.url(forResource: "Changelog", withExtension: "tsv"),
              let table = try? String(contentsOf: url, encoding: .utf8) else { return [] }
        return releases(lines(in: table))
    }

    static func lines(in table: String) -> [Line] {
        table.split(whereSeparator: \.isNewline).dropFirst().compactMap { row in
            let fields = row.split(separator: "\t", omittingEmptySubsequences: false).map(String.init)
            guard fields.count == 5, !fields[1].isEmpty, !fields[4].isEmpty else { return nil }
            return Line(version: fields[0], area: fields[1], key: fields[2], plan: fields[3] == "yes", text: fields[4])
        }
    }

    static func releases(_ lines: [Line]) -> [Release] {
        var versions: [String] = []
        for line in lines where !versions.contains(line.version) { versions.append(line.version) }
        versions.sort { newer($0, than: $1) }
        return versions.map { version in
            let mine = lines.filter { $0.version == version }
            var names: [String] = []
            for line in mine where !names.contains(line.area) { names.append(line.area) }
            return Release(version: version, areas: names.map { name in
                Area(name: name, lines: mine.filter { $0.area == name })
            })
        }
    }

    static func newer(_ one: String, than other: String) -> Bool {
        if one == unreleased { return other != unreleased }
        if other == unreleased { return false }
        let left = one.split(separator: ".").map { Int($0) ?? 0 }
        let right = other.split(separator: ".").map { Int($0) ?? 0 }
        for index in 0..<max(left.count, right.count) {
            let a = index < left.count ? left[index] : 0
            let b = index < right.count ? right[index] : 0
            if a != b { return a > b }
        }
        return false
    }
}
