import Foundation

enum ArtworkDownload {
    static func data(for request: URLRequest, limit: Int) async -> Data? {
        guard ArtworkLimits.isWebAddress(request.url),
              let (bytes, response) = try? await URLSession.shared.bytes(for: request) else { return nil }
        guard ArtworkLimits.isGoodAnswer(status: (response as? HTTPURLResponse)?.statusCode),
              let data = try? await ArtworkLimits.collect(bytes, limit: limit, expected: response.expectedContentLength)
        else {
            bytes.task.cancel()
            return nil
        }
        return data
    }
}
