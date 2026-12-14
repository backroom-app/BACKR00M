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

    static func album(title: String, artist: String, apple: String?) async -> DescriptionSource.Pick? {
        if let pick = DescriptionSource.pick(apple: apple, wikipedia: nil) { return pick }
        let key = "album|" + CatalogMerge.folded("\(title)|\(artist)")
        let found = try? await saved.value(key, subject: title) { _ in
            WikipediaFind(text: try await ArtistPhotos.wikipediaText(album: title, artist: artist))
        }
        return DescriptionSource.pick(apple: nil, wikipedia: found?.text)
    }

    static func artist(_ name: String, apple: String?) async -> DescriptionSource.Pick? {
        if let pick = DescriptionSource.pick(apple: apple, wikipedia: nil) { return pick }
        let key = "artist|" + CatalogMerge.folded(name)
        let found = try? await saved.value(key, subject: name) { _ in
            WikipediaFind(text: try await ArtistPhotos.wikipediaText(artist: name))
        }
        return DescriptionSource.pick(apple: nil, wikipedia: found?.text)
    }
}
