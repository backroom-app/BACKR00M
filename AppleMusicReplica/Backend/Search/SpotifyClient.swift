import Combine
import Foundation
import os

@MainActor
final class SpotifyClient: ObservableObject {
    static let shared = SpotifyClient()

    struct Track: Sendable {
        let id: String
        let title: String
        let artist: String
        let album: String?
        let duration: TimeInterval?
    }

    @Published private(set) var lastError: String?

    private struct TokenResponse: Decodable {
        let access_token: String
        let expires_in: Int
    }

    private struct SearchResponse: Decodable {
        struct Tracks: Decodable { let items: [Item]? }
        struct Item: Decodable {
            struct Artist: Decodable { let name: String? }
            struct Album: Decodable { let name: String? }
            let id: String
            let name: String?
            let artists: [Artist]?
            let album: Album?
            let duration_ms: Int?
        }
        let tracks: Tracks?
    }

    private var token: String?
    private var tokenExpiry: Date?
    /// Single-flight token minting: a burst of keystrokes must not mint a token
    /// per request. Spotify's client-credentials tokens last an hour.
    private var tokenTask: Task<String?, Never>?

    private init() {}

    func ranking(for query: String, limit: Int = 25) async -> [String] {
        guard SpotifySettings.shared.isConfigured else { return [] }
        let tracks = await search(query, limit: limit)
        guard !tracks.isEmpty else { return [] }

        var seen = Set<String>()
        var keys: [String] = []
        for track in tracks {
            let key = CatalogMerge.matchKey(title: track.title, artist: track.artist)
            if seen.insert(key).inserted { keys.append(key) }
        }
        return keys
    }

    func search(_ query: String, limit: Int = 25) async -> [Track] {
        guard let data = await request(
            path: "v1/search",
            query: [
                URLQueryItem(name: "q", value: query),
                URLQueryItem(name: "type", value: "track"),
                URLQueryItem(name: "limit", value: String(min(max(limit, 1), 50))),
            ]
        ) else { return [] }

        guard let decoded = try? JSONDecoder().decode(SearchResponse.self, from: data) else {
            record("Unexpected response from Spotify.")
            return []
        }
        lastError = nil

        return (decoded.tracks?.items ?? []).map { item in
            Track(
                id: item.id,
                title: item.name ?? "",
                artist: (item.artists ?? []).compactMap(\.name).joined(separator: ", "),
                album: item.album?.name,
                duration: item.duration_ms.map { Double($0) / 1000 }
            )
        }
    }

    func invalidateToken() {
        token = nil
        tokenExpiry = nil
    }

    private func request(path: String, query: [URLQueryItem]) async -> Data? {
        guard let token = await accessToken() else { return nil }

        var components = URLComponents(string: "https://api.spotify.com/\(path)")
        components?.queryItems = query
        guard let url = components?.plusSafeURL else { return nil }

        var request = URLRequest(url: url)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.timeoutInterval = 8

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse else { return nil }
            switch http.statusCode {
            case 200...299:
                return data
            case 401:
                // Token died mid-flight (revoked key, or a clock skew past
                // expiry): drop it and let the caller's next attempt re-mint.
                invalidateToken()
                record("Spotify rejected the credentials.")
                return nil
            case 429:
                record("Spotify is rate limiting this app.")
                return nil
            default:
                record("Spotify returned HTTP \(http.statusCode).")
                return nil
            }
        } catch {
            record("Couldn't reach Spotify.")
            return nil
        }
    }

    func connect() async -> Bool {
        token = nil
        tokenExpiry = nil
        return await accessToken() != nil
    }

    private func accessToken() async -> String? {
        if let token, let expiry = tokenExpiry, expiry > Date() { return token }
        if let inFlight = tokenTask { return await inFlight.value }

        let task = Task<String?, Never> { [weak self] in
            guard let self else { return nil }
            let minted = await self.mintToken()
            await MainActor.run { [weak self] in self?.tokenTask = nil }
            return minted
        }
        tokenTask = task
        return await task.value
    }

    private func mintToken() async -> String? {
        guard let credentials = SpotifySettings.shared.basicAuthorization() else {
            record("Add a Spotify Client ID and Secret in Settings.")
            return nil
        }

        var request = URLRequest(url: URL(string: "https://accounts.spotify.com/api/token")!)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        request.setValue("Basic \(credentials)", forHTTPHeaderField: "Authorization")
        request.httpBody = Data("grant_type=client_credentials".utf8)
        request.timeoutInterval = 8

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
                let status = (response as? HTTPURLResponse)?.statusCode ?? -1
                record(status == 400 || status == 401
                       ? "Spotify rejected the Client ID or Secret."
                       : "Spotify sign-in failed (HTTP \(status)).")
                return nil
            }
            guard let decoded = try? JSONDecoder().decode(TokenResponse.self, from: data) else {
                record("Unexpected token response from Spotify.")
                return nil
            }
            lastError = nil
            token = decoded.access_token
            tokenExpiry = Date().addingTimeInterval(TimeInterval(max(decoded.expires_in - 60, 30)))
            return decoded.access_token
        } catch {
            record("Couldn't reach Spotify.")
            return nil
        }
    }

    private func record(_ message: String) {
        if lastError != message {
            os_log(.info, "[Spotify] %{public}@", message)
        }
        lastError = message
    }
}
