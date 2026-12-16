import Foundation

enum OtherCovers {
    @MainActor
    static func find(album: String, artist: String, year: Int?) async -> [CoverChoice] {
        guard let query = CoverChoice.query(album: album, artist: artist, year: year) else { return [] }
        return await ModuleRegistry.shared.covers(query)
    }

    static func download(_ url: URL) async -> Data? {
        var request = URLRequest(url: url)
        request.timeoutInterval = ArtworkLimits.coverTimeout
        return await ArtworkDownload.data(for: request, limit: ArtworkLimits.stillBytes)
    }
}
