// VitrineNowPlayingAdapter.swift
// Bridges the app's backend into the Vitrine fullscreen player:
// covers from ArtworkCache (network fallback), synced lines from
// LyricsService (Unison TTML richsync / QQ / LRCLIB / sidecar — whichever won),
// mapped onto VitrineLyricLine with Vitrine's end-time rule (next line's start;
// last line runs to the track end, capped like SGLyricsClip's 2–8 s window).
// Unsynced sheets map to [] so the player shows its no-lyrics state instead of
// pinning a 0-timed line — the equivalent of Vitrine showing moving artwork
// plain for tracks with no synced lines.

import SwiftUI

@MainActor
final class VitrineNowPlayingAdapter: ObservableObject {
    @Published var cover: UIImage?
    @Published var lines: [VitrineLyricLine] = []
    @Published var ready = false
    private(set) var key = ""

    func load(track: MediaItem) async {
        guard track.id != key else { return }
        key = track.id
        ready = false
        cover = nil
        lines = []
        async let img: UIImage? = Self.loadCover(url: track.artworkURL)
        async let lyr: Lyrics? = LyricsService.lyrics(for: track)
        let (c, l) = await (img, lyr)
        guard track.id == key else { return }
        cover = c
        lines = Self.vitrineLines(from: l, durationMs: Int((track.duration ?? 0) * 1000))
        ready = true
    }

    static func vitrineLines(from lyrics: Lyrics?, durationMs: Int) -> [VitrineLyricLine] {
        guard let lyrics else { return [] }
        let timed = lyrics.lines.compactMap { line -> (ms: Int, line: LyricLine)? in
            guard let t = line.time else { return nil }
            return (Int((t * 1000).rounded()), line)
        }
        .sorted { $0.ms < $1.ms }
        guard !timed.isEmpty else { return [] }
        return timed.enumerated().map { i, entry in
            let start = max(0, entry.ms)
            let end: Int
            if i + 1 < timed.count {
                end = max(start + 1, timed[i + 1].ms)
            } else if durationMs > start {
                // Last line: sing to the end, capped at +8 s like Vitrine's clip window.
                end = min(durationMs, start + 8000)
            } else {
                end = start + 4000
            }
            let words: [(start: Int, end: Int, text: String)]? = entry.line.words.isEmpty ? nil :
                entry.line.words.map {
                    (Int(($0.start * 1000).rounded()), Int(($0.end * 1000).rounded()),
                     $0.text.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression))
                }
            return VitrineLyricLine(startMs: start, endMs: end, text: entry.line.text, wordTimes: words)
        }
    }

    private static func loadCover(url: URL?) async -> UIImage? {
        if let hit = ArtworkCache.shared.image(for: url) { return hit }
        guard let url else { return nil }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            return UIImage(data: data)
        } catch {
            return nil
        }
    }
}

/// Fullscreen host: owns the adapter, observes the player clock so the sung
/// line tracks the music, seeks through the host's scrub path (line start +
/// delay, as Vitrine's lyric tap does).
struct VitrineNowPlayingHost: View {
    @StateObject private var adapter = VitrineNowPlayingAdapter()
    let track: MediaItem
    @ObservedObject var clock: PlaybackClock
    let duration: TimeInterval
    var lyricDelayMs: Int = 0
    let onSeek: (TimeInterval) -> Void
    let onClose: () -> Void
    /// Warms the NEXT track's animated cover while this one plays
    /// (Vitrine's SGMotionFollower fetch-ahead).
    var prefetchNext: MediaItem? = nil

    private var adapterIsCurrent: Bool { adapter.key == track.id }

    var body: some View {
        VitrineFullscreenPlayer(
            artist: track.artistName,
            album: track.albumTitle ?? track.title,
            cover: adapterIsCurrent ? adapter.cover : nil,
            lines: adapterIsCurrent ? adapter.lines : [],
            currentTimeMs: Int((clock.time * 1000).rounded()),
            lyricDelayMs: lyricDelayMs,
            lyricsReady: adapterIsCurrent && adapter.ready,
            onSeek: { onSeek(TimeInterval($0) / 1000) },
            onClose: onClose
        )
        .task(id: track.id) { await adapter.load(track: track) }
        .task(id: prefetchNext?.id) {
            if let n = prefetchNext {
                VitrineMotionLoader().prefetch(artist: n.artistName, album: n.albumTitle ?? n.title)
            }
        }
    }
}
