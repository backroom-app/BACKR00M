import Foundation

@MainActor
enum ArtistPhotos {
    private static let side = 600
    private static let checkSide = 64
    private static let checkPixels = 16
    static let answerBytes = 512_000
    static let answerSeconds: TimeInterval = 20

    private static let saved = Store<String, ArtistPhotoFind>(StorePolicy(
        name: "ArtistPhotos",
        version: 2,
        memoryLimit: 400,
        isFresh: { find, age in ArtistPhotoRules.isFresh(find.template, age: age) },
        shouldSave: { ArtistPhotoRules.shouldSave($0.template) },
        discardAfter: 180 * 24 * 60 * 60
    ))

    static func cached(_ name: String) -> URL? {
        url(saved.cached(key(name)).value)
    }

    static func credit(_ name: String) -> String? {
        saved.cached(key(name)).value?.credit
    }

    private static var waiting: [String: [UUID: AsyncStream<URL>.Continuation]] = [:]

    static func photo(_ name: String) async -> URL? {
        let stored = try? await saved.value(key(name), subject: name) { load in
            await find(name) ?? load.current.flatMap { ArtistPhotoRules.isPhoto($0.template) ? $0 : nil }
                ?? ArtistPhotoFind(template: "")
        }
        let found = url(stored)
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
            Work.onMain { forget(id, wanted) }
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

    private static func url(_ find: ArtistPhotoFind?) -> URL? {
        find.flatMap { ArtistPhotoRules.photoURL($0) { SearchHTTP.filled($0, width: side, height: side) } }
    }

    private static func find(_ name: String) async -> ArtistPhotoFind? {
        let apple = await applePhoto(name)
        if let apple, ArtistPhotoRules.isPhoto(apple) {
            let flat = await isFlat(apple)
            if !flat { return ArtistPhotoFind(template: apple) }
        }
        let commons = await commonsPhoto(name)
        if case .found(let find) = commons { return find }
        if let tracker = await TrackerArtistPhotos.photo(name) {
            return ArtistPhotoFind(template: tracker.absoluteString, kind: .tracker)
        }
        guard case .missing = commons, apple != nil else { return nil }
        return ArtistPhotoFind(template: ArtistPhotoRules.noPhoto)
    }

    private static func applePhoto(_ name: String) async -> String? {
        guard let id = await ArtistPageLink.id(name) else { return nil }
        guard !id.isEmpty else { return ArtistPhotoRules.noPhoto }
        let amp = await AppleSearchSuggestions.shared.artistPhoto(artistID: id)
        if let amp, ArtistPhotoRules.isPhoto(amp) { return amp }
        guard let html = await AppleArtistPageFetch.html(artistID: id) else { return nil }
        let page = await Work.background { ArtistPhotoRules.photo(inPage: AppleSearchRanking.pageData(in: html)) }
        return ArtistPhotoRules.photo(amp: amp, page: page)
    }

    private static func isFlat(_ template: String) async -> Bool {
        guard let small = SearchHTTP.filled(template, width: checkSide, height: checkSide),
              let data = await Covers.fetch(URLRequest(url: small))
        else { return false }
        let side = checkPixels
        let colors = await Work.background(.utility) { Covers.rgba(data, side: side) }
        return colors.map(ArtistPhotoRules.isFlat(rgba:)) ?? false
    }

    private enum Commons {
        case found(ArtistPhotoFind)
        case missing
        case unknown
    }

    private static func commonsPhoto(_ name: String) async -> Commons {
        guard let search = await answer("https://www.wikidata.org/w/api.php", [
            "action": "wbsearchentities", "search": name, "language": "en", "uselang": "en",
            "type": "item", "limit": "10", "format": "json",
        ]) else { return .unknown }
        for id in ArtistPhotoRules.wikidataCandidates(inSearch: search, name: name).prefix(3) {
            guard let claims = await answer("https://www.wikidata.org/w/api.php", [
                "action": "wbgetclaims", "entity": id, "property": "P18", "format": "json",
            ]) else { return .unknown }
            guard let file = ArtistPhotoRules.commonsFile(inClaims: claims) else { continue }
            guard let info = await answer("https://commons.wikimedia.org/w/api.php", [
                "action": "query", "prop": "imageinfo", "iiprop": "url|extmetadata", "iiurlwidth": String(side),
                "iiextmetadatafilter": "LicenseShortName|Artist|NonFree", "titles": "File:\(file)", "format": "json",
            ]) else { return .unknown }
            guard let image = ArtistPhotoRules.commonsImage(inInfo: info) else { continue }
            let author = image.author.map(HTMLText.plain).flatMap { $0.isEmpty ? nil : $0 }
            guard author != nil || ArtistPhotoRules.isPublicDomain(image.license) else { continue }
            return .found(ArtistPhotoFind(template: image.url,
                                          credit: ArtistPhotoRules.credit(author: author, license: image.license),
                                          kind: .commons))
        }
        return .missing
    }

    static func answer(_ address: String, _ query: [String: String]) async -> Data? {
        var components = URLComponents(string: address)
        components?.queryItems = query.sorted { $0.key < $1.key }.map { URLQueryItem(name: $0.key, value: $0.value) }
        guard let url = components?.plusSafeURL else { return nil }
        var request = URLRequest(url: url)
        request.timeoutInterval = answerSeconds
        request.setValue("Backroom/1.0 (iOS)", forHTTPHeaderField: "User-Agent")
        return await BoundedFetch.data(for: request, limit: answerBytes)
    }
}

extension ArtistPhotos {
    private static let wikidata = "https://www.wikidata.org/w/api.php"

    private static func artistItems(_ name: String) async throws -> [String] {
        guard let search = await answer(wikidata, [
            "action": "wbsearchentities", "search": name, "language": "en", "uselang": "en",
            "type": "item", "limit": "10", "format": "json",
        ]) else { throw WikipediaMiss() }
        return Array(ArtistPhotoRules.wikidataCandidates(inSearch: search, name: name).prefix(3))
    }

    private static func entity(_ id: String) async throws -> Data {
        guard let data = await answer(wikidata, [
            "action": "wbgetentities", "ids": id, "props": "claims|sitelinks", "sitefilter": "enwiki", "format": "json",
        ]) else { throw WikipediaMiss() }
        return data
    }

    private static func summary(of title: String) async throws -> WikipediaText? {
        let page = title.replacingOccurrences(of: " ", with: "_")
        var allowed = CharacterSet.urlPathAllowed
        allowed.remove(charactersIn: "/&?#")
        guard let encoded = page.addingPercentEncoding(withAllowedCharacters: allowed),
              let url = URL(string: "https://en.wikipedia.org/api/rest_v1/page/summary/\(encoded)") else { return nil }
        var request = URLRequest(url: url)
        request.timeoutInterval = answerSeconds
        request.setValue("Backroom/1.0 (iOS)", forHTTPHeaderField: "User-Agent")
        guard let data = await BoundedFetch.data(for: request, limit: answerBytes) else { throw WikipediaMiss() }
        return DescriptionSource.summary(in: data)
    }

    static func wikipediaText(artist name: String) async throws -> WikipediaText? {
        for id in try await artistItems(name) {
            if let title = DescriptionSource.englishTitle(inEntity: try await entity(id), id: id) {
                return try await summary(of: title)
            }
        }
        return nil
    }

    static func wikipediaText(album title: String, artist name: String) async throws -> WikipediaText? {
        let performers = try await artistItems(name)
        guard !performers.isEmpty else { return nil }
        guard let search = await answer(wikidata, [
            "action": "wbsearchentities", "search": title, "language": "en", "uselang": "en",
            "type": "item", "limit": "10", "format": "json",
        ]) else { throw WikipediaMiss() }
        for id in DescriptionSource.albumCandidates(inSearch: search, title: title).prefix(3) {
            let data = try await entity(id)
            guard performers.contains(where: { DescriptionSource.isAlbum(inEntity: data, id: id, performer: $0) }),
                  let page = DescriptionSource.englishTitle(inEntity: data, id: id) else { continue }
            return try await summary(of: page)
        }
        return nil
    }
}

struct WikipediaMiss: Error {}
