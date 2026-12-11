import Foundation

@MainActor
enum ArtistPhotos {
    private static let side = 600

    private static let templates = Store<String, String>(StorePolicy(
        name: "ArtistPhotos",
        version: 1,
        memoryLimit: 400,
        isFresh: { template, age in ArtistPhotoRules.isFresh(template, age: age) },
        shouldSave: { ArtistPhotoRules.shouldSave($0) },
        discardAfter: 180 * 24 * 60 * 60
    ))

    static func cached(_ name: String) -> URL? {
        url(templates.cached(key(name)).value)
    }

    private static var waiting: [String: [UUID: AsyncStream<URL>.Continuation]] = [:]

    static func photo(_ name: String) async -> URL? {
        let template = try? await templates.value(key(name), subject: name) { load in
            await find(name) ?? load.current.flatMap { ArtistPhotoRules.isPhoto($0) ? $0 : nil } ?? ""
        }
        let found = url(template)
        if let found, let views = waiting[key(name)] {
            for view in views.values { view.yield(found) }
        }
        return found
    }

    static func finds(of name: String) -> AsyncStream<URL> {
        let wanted = key(name)
        let id = UUID()
        let (stream, continuation) = AsyncStream.makeStream(of: URL.self, bufferingPolicy: .bufferingNewest(1))
        waiting[wanted, default: [:]][id] = continuation
        continuation.onTermination = { _ in
            Task { @MainActor in forget(id, wanted) }
        }
        return stream
    }

    private static func forget(_ id: UUID, _ wanted: String) {
        waiting[wanted]?[id] = nil
        if waiting[wanted]?.isEmpty == true { waiting[wanted] = nil }
    }

    private static func key(_ name: String) -> String {
        CatalogMerge.folded(name).trimmingCharacters(in: .whitespaces)
    }

    private static func url(_ template: String?) -> URL? {
        template.flatMap { ArtistPhotoRules.isPhoto($0) ? SearchHTTP.filled($0, width: side, height: side) : nil }
    }

    private static func find(_ name: String) async -> String? {
        guard let id = await ArtistPageLink.id(name) else { return nil }
        guard !id.isEmpty else { return ArtistPhotoRules.noPhoto }
        let amp = await AppleSearchSuggestions.shared.artistPhoto(artistID: id)
        if let amp, ArtistPhotoRules.isPhoto(amp) { return amp }
        guard let html = await AppleArtistPageFetch.html(artistID: id) else { return nil }
        let page = await Work.background { ArtistPhotoRules.photo(inPage: AppleSearchRanking.pageData(in: html)) }
        return ArtistPhotoRules.photo(amp: amp, page: page)
    }
}
