import Foundation

enum ArtworkDownload {
    static func data(for request: URLRequest, limit: Int) async -> Data? {
        await outcome(for: request, limit: limit).data
    }

    static func outcome(for request: URLRequest, limit: Int, onlyTooBigRefused: Bool = false) async -> ArtworkLimits.Outcome {
        await BoundedFetch.answer(for: request, limit: limit, onlyTooBigRefused: onlyTooBigRefused).outcome
    }
}
