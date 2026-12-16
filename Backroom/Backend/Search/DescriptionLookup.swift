import Foundation

struct WikipediaFind: Codable, Sendable {
    var text: WikipediaText?
}

@MainActor
enum DescriptionLookup {
    private static let saved = Store<String, WikipediaFind>(StorePolicy(
        name: "WikipediaDescriptions",
        version: 1,
        memoryLimit: 200,
        isFresh: { find, age in DescriptionSource.isFresh(found: find.text != nil, age: age) },
        shouldSave: { _ in true },
        discardAfter: 90 * 24 * 60 * 60
    ))

    static func album(title: String, artist: String) async -> String? {
        guard ModuleRegistry.shared.describes else { return nil }
        let key = "album|" + CatalogMerge.folded("\(title)|\(artist)")
        let found = try? await saved.value(key, subject: title) { _ in
            WikipediaFind(text: try await ModuleRegistry.shared.description(["kind": "album", "title": title, "artist": artist]))
        }
        return DescriptionSource.note(wikipedia: found?.text)
    }

    static func artist(_ name: String) async -> String? {
        guard ModuleRegistry.shared.describes else { return nil }
        let key = "artist|" + CatalogMerge.folded(name)
        let found = try? await saved.value(key, subject: name) { _ in
            WikipediaFind(text: try await ModuleRegistry.shared.description(["kind": "artist", "artist": name]))
        }
        return DescriptionSource.note(wikipedia: found?.text)
    }
}
