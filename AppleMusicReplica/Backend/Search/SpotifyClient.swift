import Combine
import Foundation
import os

/// Spotify's Web API, used as a **ranking authority** and nothing else.
///
/// Why it earns a place here: Apple, Deezer, YouTube and Audius collectively
/// answer "does this recording exist" well, but they order their results
/// differently and describe the same song several ways. Spotify's search is the
/// best available answer to "which recording did the user actually mean", so
/// its result order decides how our merged catalog is *listed*.
///
/// What it deliberately does not do:
///
/// * **It is not a playback source.** Nothing here ever produces a row. A track
///   that only Spotify has is a track this app cannot play, so it is dropped
///   rather than shown greyed out — the catalog stays exactly the set of
///   playable recordings our own providers returned.
/// * **It never logs anyone in.** Client credentials, no scopes, no user
///   account, no library access.
/// * **It can fail.** With no credentials, a rejected key, or a network
///   problem, `ranking(for:)` returns empty and search keeps its own ordering.
///   Spotify can never thin the results, only reorder them.
///
/// Matching reuses `CatalogMerge.matchKey`, the same identity rule that merges
/// our own providers, so a row that merged internally also matches here.
@MainActor
final class SpotifyClient: ObservableObject {
    static let shared = SpotifyClient()

    /// A search hit, reduced to what ordering needs.
    struct Track: Sendable {
        let id: String
        let title: String
        let artist: String
        let album: String?
        let duration: TimeInterval?
    }

    /// Non-nil when Spotify is configured but unhappy — surfaced in Settings so
    /// a wrong key is visible instead of silently ignored.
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

    // MARK: - Ranking

    /// Ordered match keys for a query, best first. Empty whenever Spotify is
    /// unconfigured, disabled, or unavailable — callers treat that as "keep our
    /// own order".
    func ranking(for query: String, limit: Int = 25) async -> [String] {
        guard SpotifySettings.shared.isConfigured else { return [] }
        let tracks = await search(query, limit: limit)
        guard !tracks.isEmpty else { return [] }

        // Deduplicate by identity, keeping the *first* occurrence: an album
        // version and a single version of one song collapse to a single
        // ranking position rather than two.
        var seen = Set<String>()
        var keys: [String] = []
        for track in tracks {
            let key = CatalogMerge.matchKey(title: track.title, artist: track.artist)
            if seen.insert(key).inserted { keys.append(key) }
        }
        return keys
    }

    /// Raw search, ordered exactly as Spotify returned it.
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

    /// Drop the cached token — after a rejected key, so the next search mints a
    /// fresh one instead of retrying a known-bad token forever.
    func invalidateToken() {
        token = nil
        tokenExpiry = nil
    }

    // MARK: - Transport

    private func request(path: String, query: [URLQueryItem]) async -> Data? {
        guard let token = await accessToken() else { return nil }

        var components = URLComponents(string: "https://api.spotify.com/\(path)")
        components?.queryItems = query
        guard let url = components?.url else { return nil }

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

    /// A cached bearer token, minted on demand and shared between concurrent
    /// callers.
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
        guard let credentials = SpotifySettings.shared.credentials() else {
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
            // Refresh a minute early so a token can't expire mid-request.
            tokenExpiry = Date().addingTimeInterval(TimeInterval(max(decoded.expires_in - 60, 30)))
            return decoded.access_token
        } catch {
            record("Couldn't reach Spotify.")
            return nil
        }
    }

    /// Publish a user-facing problem once, and log it for the console.
    private func record(_ message: String) {
        if lastError != message {
            os_log(.info, "[Spotify] %{public}@", message)
        }
        lastError = message
    }
}
