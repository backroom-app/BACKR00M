import Foundation

@MainActor
enum ArtistPhotos {
    private static let side = 600

    private static let templates = Store<String, String>(StorePolicy(
        name: "ArtistPhotos",
        version: 1,
        memoryLimit: 400,
        isFresh: { template, age in ArtistPhotoRules.isFresh(template, age: age) },
        shouldSave: { !$0.isEmpty },
        discardAfter: 180 * 24 * 60 * 60
    ))

    static func cached(_ name: String) -> URL? {
        url(templates.cached(key(name)).value)
    }

    static func photo(_ name: String) async -> URL? {
        let template = try? await templates.value(key(name), subject: name) { load in
            await find(name) ?? load.current ?? ""
        }
        return url(template)
    }

    private static func key(_ name: String) -> String {
        CatalogMerge.folded(name).trimmingCharacters(in: .whitespaces)
    }

    private static func url(_ template: String?) -> URL? {
        template.flatMap { SearchHTTP.filled($0, width: side, height: side) }
    }

    private static func find(_ name: String) async -> String? {
        guard let artist = await ArtistPageLink.find(name) else { return nil }
        if let template = await AppleSearchSuggestions.shared.artistPhotoTemplate(artistID: artist.artistID) {
            return template
        }
        guard let html = await AppleArtistPageFetch.html(artistID: artist.artistID) else { return nil }
        return await Work.background { ArtistPhotoRules.template(inPage: AppleSearchRanking.pageData(in: html)) }
    }
}
