import Foundation

/// Lyrics resolution. MusicKit does not expose lyric text publicly, so:
/// - local files → look for a `.lrc` sidecar next to the audio;
/// - catalog tracks → LRCLIB public API (`lrclib.net/api/get`), the same kind
///   of community provider spicy-lyrics-style clients use.
/// Both return the same `Lyrics` model the future UI renders.
enum LyricsService {
    struct LRCLIBResponse: Decodable, Sendable {
        let trackName: String?
        let artistName: String?
        let albumName: String?
        let duration: Int?
        let instrumental: Bool?
        let plainLyrics: String?
        let syncedLyrics: String?
    }

    static func lyrics(for track: MediaItem) async -> Lyrics? {
        switch track.source {
        case .localFile(let url):
            // Prefer a .lrc sidecar next to the audio; fall back to the
            // LRCLIB community database keyed on the real tags.
            let lrcURL = url.deletingPathExtension().appendingPathExtension("lrc")
            if let text = try? String(contentsOf: lrcURL, encoding: .utf8) {
                return parseLRC(text)
            }
            return await lrclib(track)
        case .moduleTrack:
            // Module hits have no sidecar — LRCLIB (tag-keyed) applies.
            return await lrclib(track)
        }
    }

    // MARK: - LRCLIB

    private static func lrclib(_ track: MediaItem) async -> Lyrics? {
        guard var components = URLComponents(string: "https://lrclib.net/api/get") else {
            return nil
        }
        var query: [URLQueryItem] = [
            URLQueryItem(name: "artist_name", value: track.artistName),
            URLQueryItem(name: "track_name", value: track.title),
        ]
        if let album = track.albumTitle { query.append(.init(name: "album_name", value: album)) }
        if let duration = track.duration { query.append(.init(name: "duration", value: String(Int(duration.rounded())))) }
        components.queryItems = query
        guard let url = components.url else { return nil }

        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let response = try JSONDecoder().decode(LRCLIBResponse.self, from: data)
            if let synced = response.syncedLyrics, !synced.isEmpty {
                return parseLRC(synced)
            }
            if let plain = response.plainLyrics, !plain.isEmpty {
                return Lyrics(lines: plain
                    .split(separator: "\n", omittingEmptySubsequences: false)
                    .map { LyricLine(time: nil, text: String($0)) })
            }
            return nil
        } catch {
            return nil
        }
    }

    // MARK: - LRC

    /// LRC: `[mm:ss.xx]` (and `[mm:ss]`) timestamped lines. Handles multiple
    /// timestamps per line, skips metadata tags like `[ti:]`/`[ar:]`, and
    /// keeps untagged lines as unsynced lyrics.
    static func parseLRC(_ text: String) -> Lyrics {
        var lines: [LyricLine] = []
        let timeTag = /\[(\d{1,3}):(\d{1,2})(?:[.:](\d{1,3}))?\]/
        for raw in text.split(separator: "\n", omittingEmptySubsequences: false) {
            var remaining = Substring(raw)
            var times: [TimeInterval] = []
            while let match = remaining.firstMatch(of: timeTag) {
                let minutes = Double(match.1) ?? 0
                let seconds = Double(match.2) ?? 0
                let fraction = Double(match.3 ?? "") ?? 0
                let fractionSeconds = fraction / (match.3.map { $0.count } == 2 ? 100 : 1000)
                times.append(minutes * 60 + seconds + fractionSeconds)
                remaining = remaining[match.range.upperBound...]
            }
            let content = remaining.trimmingCharacters(in: .whitespaces)
            guard !content.isEmpty, !content.hasPrefix("[") else { continue }
            if times.isEmpty {
                lines.append(LyricLine(time: nil, text: content))
            } else {
                for time in times {
                    lines.append(LyricLine(time: time, text: content))
                }
            }
        }
        return Lyrics(lines: lines)
    }
}
