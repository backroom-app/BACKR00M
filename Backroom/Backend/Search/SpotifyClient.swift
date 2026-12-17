import Combine
import Foundation
import os

@MainActor
final class SpotifyClient: ObservableObject {
    static let shared = SpotifyClient()

    @Published private(set) var lastError: Notice?

    private struct TokenResponse: Decodable {
        let access_token: String
        let expires_in: Int
    }

    private struct SearchResponse: Decodable {
        struct Tracks: Decodable { let items: [Item]? }
        struct Item: Decodable {
            struct Artist: Decodable { let name: String? }
            let name: String?
            let artists: [Artist]?
        }
        let tracks: Tracks?
    }

    private struct Token {
        let value: String
        let expiry: Date
        let credentials: String
    }

    private var token: Token?
    private var tokenTask: (credentials: String, task: Task<Token?, Never>)?

    private static let renewBeforeExpirySeconds = 60
    private static let shortestTokenLifeSeconds = 30
    private nonisolated static let maxSearchResults = 10

    private init() {}

    nonisolated static func pausedUntil(retryAfter: String?, now: Date) -> Date? {
        guard let seconds = retryAfter.flatMap({ TimeInterval($0.trimmingCharacters(in: .whitespaces)) }),
              seconds > 0 else { return nil }
        return now.addingTimeInterval(seconds)
    }

    private var pausedUntil: Date?
    private var lastAnswer: (status: Int, retryAfter: String?)?

    nonisolated static func searchLimit(_ wanted: Int) -> Int {
        min(max(wanted, 1), maxSearchResults)
    }

    func ranking(for query: String, limit: Int) async -> [String] {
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

    private func search(_ query: String, limit: Int) async -> [(title: String, artist: String)] {
        guard let data = await request(
            path: "v1/search",
            query: [
                URLQueryItem(name: "q", value: query),
                URLQueryItem(name: "type", value: "track"),
                URLQueryItem(name: "limit", value: String(Self.searchLimit(limit))),
            ]
        ) else { return [] }

        guard let decoded = try? JSONDecoder().decode(SearchResponse.self, from: data) else {
            record("Unexpected response from Spotify.")
            return []
        }
        lastError = nil

        return (decoded.tracks?.items ?? []).map { item in
            (title: item.name ?? "", artist: (item.artists ?? []).compactMap(\.name).joined(separator: ", "))
        }
    }

    private struct PlaylistPage: Decodable {
        struct Entry: Decodable {
            struct Track: Decodable {
                struct Named: Decodable { let name: String? }
                let name: String?
                let artists: [Named]?
                let album: Named?
            }
            let track: Track?
        }
        let items: [Entry]?
        let next: String?
    }

    private struct PlaylistHead: Decodable {
        let name: String?
    }

    private static let playlistPage = 100
    private static let playlistPageCap = 100

    func playlist(_ id: String) async -> ImportedList? {
        lastError = nil
        lastAnswer = nil
        guard let head = await request(path: "v1/playlists/\(id)", query: [URLQueryItem(name: "fields", value: "name")]),
              let name = (try? JSONDecoder().decode(PlaylistHead.self, from: head))?.name else { return playlistFailed() }
        var songs: [ImportedSong] = []
        var offset = 0
        for _ in 0..<Self.playlistPageCap {
            guard let data = await request(path: "v1/playlists/\(id)/tracks", query: [
                URLQueryItem(name: "fields", value: "items(track(name,artists(name),album(name))),next"),
                URLQueryItem(name: "limit", value: String(Self.playlistPage)),
                URLQueryItem(name: "offset", value: String(offset)),
            ]), let page = try? JSONDecoder().decode(PlaylistPage.self, from: data) else { return playlistFailed() }
            for entry in page.items ?? [] {
                guard let track = entry.track, let title = track.name, !title.isEmpty else { continue }
                let artist = (track.artists ?? []).compactMap(\.name).joined(separator: ", ")
                guard !artist.isEmpty else { continue }
                songs.append(ImportedSong(title: title, artist: artist, album: track.album?.name))
            }
            guard page.next != nil else { break }
            offset += Self.playlistPage
        }
        lastError = nil
        return ImportedList(name: name, songs: songs)
    }

    private func playlistFailed() -> ImportedList? {
        if let pausedUntil, pausedUntil > Date() {
            record(SpotifyImportProblem.limited(seconds: ImportPace.secondsLeft(until: pausedUntil, now: Date())).notice)
        } else if let lastAnswer, let problem = SpotifyImportProblem.of(
            status: lastAnswer.status, retryAfter: ImportPace.retryAfter(lastAnswer.retryAfter, now: Date())) {
            record(problem.notice)
        }
        return nil
    }

    private func invalidateToken() {
        token = nil
    }

    private func request(path: String, query: [URLQueryItem]) async -> Data? {
        if let pausedUntil, pausedUntil > Date() { return nil }
        guard let token = await accessToken() else { return nil }

        var components = URLComponents(string: "https://api.spotify.com/\(path)")
        components?.queryItems = query
        guard let url = components?.plusSafeURL else { return nil }

        var request = URLRequest(url: url)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        guard let (data, status, retryAfter) = await send(request) else { return nil }
        if !(200...299).contains(status), status != 401 { lastAnswer = (status, retryAfter) }
        switch status {
        case 200...299:
            return data
        case 401:
            invalidateToken()
            record("Spotify rejected the credentials.")
            return nil
        case 429:
            pausedUntil = Self.pausedUntil(retryAfter: retryAfter, now: Date())
            record("Spotify is rate limiting this app.")
            return nil
        default:
            record("Spotify returned HTTP \(status).")
            return nil
        }
    }

    private func send(_ request: URLRequest) async -> (data: Data, status: Int, retryAfter: String?)? {
        var request = request
        request.timeoutInterval = 8
        do {
            NetworkActivity.note(request.url, "Spotify ranking")
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse else {
                record("Couldn't reach Spotify.")
                return nil
            }
            return (data, http.statusCode, http.value(forHTTPHeaderField: "Retry-After"))
        } catch {
            if !error.isCancellation { record("Couldn't reach Spotify.") }
            return nil
        }
    }

    func connect() async -> Bool {
        invalidateToken()
        return await accessToken() != nil
    }

    private func accessToken() async -> String? {
        guard let credentials = SpotifySettings.shared.basicAuthorization() else {
            record("Add a Spotify Client ID and Secret in Settings.")
            return nil
        }
        if let token, token.credentials == credentials, token.expiry > Date() { return token.value }
        if let inFlight = tokenTask, inFlight.credentials == credentials { return await inFlight.task.value?.value }

        let task = Task {
            let minted = await mintToken(credentials: credentials)
            if tokenTask?.credentials == credentials { tokenTask = nil }
            if let minted, SpotifySettings.shared.basicAuthorization() == credentials { token = minted }
            return minted
        }
        tokenTask = (credentials, task)
        return await task.value?.value
    }

    private func mintToken(credentials: String) async -> Token? {

        var request = URLRequest(url: URL(string: "https://accounts.spotify.com/api/token")!)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        request.setValue("Basic \(credentials)", forHTTPHeaderField: "Authorization")
        request.httpBody = Data("grant_type=client_credentials".utf8)
        guard let (data, status, _) = await send(request) else { return nil }
        guard (200...299).contains(status) else {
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
        let life = max(decoded.expires_in - Self.renewBeforeExpirySeconds, Self.shortestTokenLifeSeconds)
        return Token(value: decoded.access_token, expiry: Date().addingTimeInterval(TimeInterval(life)),
                     credentials: credentials)
    }

    private func record(_ message: Notice) {
        if lastError != message {
            os_log(.info, "[Spotify] %{private}@", message.text)
        }
        lastError = message
    }
}
