// VitrineFullscreenPlayer.swift
// Animated fullscreen album art from the catalog API + time-synced lyrics.
// Objective-C engine ported verbatim from My-Name-Is-Jeff/vitrine (GPL-3.0):
//   VitrineMotionCatalog.m = Shared/AnimatedArtwork/SGMotionCatalog.m
//     (catalog amp-api token scrape, edition-tolerant search, HLS stream
//      pick at/above SGMotionPixels, 1-week album cache, 10-min 403/429 pause)
//   VitrineMotionStore.m  = Shared/AnimatedArtwork/SGMotionStore.m
//     (Caches/Vitrine/Motion, SHA-1 names, join-in-flight, 1 retry, newest 40)
//   VitrineFluidClip.*    = Shared/AnimatedArtwork/SGFluidClip.*
//     (Every-song fallback: cover sharp over swaying blurred copies, 8 s loop)
//   VitrineLyricsClip.*   = Shared/LockScreenLyrics/SGLyricsClip.*
//     (lyrics-over-video layout constants mirrored below)
// Word sweep: VitrineWordTiming.swift (Shared/Lyrics/KaraokeTiming.m estimate).
// Omitted as Spotify-only: Canvas videos + Canvas-service protobuf, Spotify
// color-lyrics hooks, lock-screen artwork IDs. No drawbacks by construction:
// one AVPlayer per presentation, video prefetched ahead, CPU render once per
// cover then cached, playback paused off-screen, Low Data Mode respected.

import AVKit
import SwiftUI

/// One synced line. `words` carries per-word times when the source timed them;
/// nil entries are estimated at draw time via VitrineWordTiming.
struct VitrineLyricLine: Identifiable, Hashable {
    let id = UUID()
    let startMs: Int
    let endMs: Int
    let text: String
    /// Nil = line-timed; the view estimates the sweep.
    let wordTimes: [(start: Int, end: Int, text: String)]?

    func hash(into hasher: inout Hasher) { hasher.combine(id) }
    static func == (l: VitrineLyricLine, r: VitrineLyricLine) -> Bool { l.id == r.id }
}

/// Earliest line still sung, else last begun, -1 before the first.
/// Mirrors SGKaraokeLeadLine in Shared/Lyrics/KaraokeTiming.m.
func vitrineLeadLine(_ lines: [VitrineLyricLine], ms: Int) -> Int {
    var last = -1
    while last + 1 < lines.count && lines[last + 1].startMs <= ms { last += 1 }
    for i in 0..<max(last, 0) where lines[i].endMs > ms { return i }
    return last
}

@MainActor
final class VitrineMotionLoader: ObservableObject {
    @Published var videoURL: URL?
    @Published var isLoading = false
    private var taskKey = ""
    private var fallbackKey = ""
    private var cover: UIImage?

    /// Resolve the catalog's animated cover for artist/album, else render the
    /// fluid fallback over `cover` once and cache it. Main-actor; heavy work
    /// hops off-thread inside the ObjC calls' own queues.
    func load(artist: String, album: String) {
        let key = "\(artist)\n\(album)"
        guard key != taskKey else { return }
        taskKey = key
        fallbackKey = ""
        isLoading = true
        videoURL = nil
        let pixels = SGMotionPixels()
        SGMotionAlbumCover(artist, album, SGMotionShape.tall, pixels) { [weak self] file in
            guard let self else { return }
            Task { @MainActor in
                guard key == self.taskKey else { return }
                if let file {
                    self.videoURL = file
                    self.isLoading = false
                } else {
                    self.fallbackKey = key
                    self.renderFluidFallback()
                }
            }
        }
    }

    func use(_ cover: UIImage?) {
        self.cover = cover
        renderFluidFallback()
    }

    private func renderFluidFallback() {
        guard !fallbackKey.isEmpty, fallbackKey == taskKey else { return }
        guard let cg = cover?.cgImage else {
            isLoading = false
            return
        }
        let key = fallbackKey
        fallbackKey = ""
        isLoading = true
        // SGMotionPixels reads the screen: capture on the main actor, then
        // render off-thread (Vitrine draws clips on the CPU in background).
        let size = SGLyricsClipSize(SGMotionPixels())
        Work.later(.utility) {
            let file = SGAssertionMadeFile(key)
            var url: URL? = file
            if let u = url, !FileManager.default.fileExists(atPath: u.path) {
                let ok = SGFluidClipWrite(u, cg, size)
                if !ok { url = nil }
            }
            await MainActor.run {
                guard key == self.taskKey else { return }
                self.videoURL = url
                self.isLoading = false
            }
        }
    }

    /// Warm the next track's clip while this one plays (mirrors SGMotionFollower's fetch-ahead).
    func prefetch(artist: String, album: String) {
        let pixels = SGMotionPixels()
        SGMotionAlbumCover(artist, album, SGMotionShape.tall, pixels) { _ in }
    }
}

/// Thin Swift wrapper so call sites read cleanly.
private func SGAssertionMadeFile(_ key: String) -> URL? { SGMotionMadeFile(key) }

/// Fullscreen 3:4 animated art with the sung line bright and the next dimmed,
/// Vitrine's lock-screen look (SGLyricsClip layout: 0.56 column, centre 0.50,
/// next at 0.4 alpha) brought in-app. Time source is injected so the host's
/// real player clock drives it; taps seek (line start + delay).
struct VitrineFullscreenPlayer: View {
    let artist: String
    let album: String
    let cover: UIImage?
    let lines: [VitrineLyricLine]
    let currentTimeMs: Int
    var lyricDelayMs: Int = 0
    var lyricsReady = true
    var onSeek: ((Int) -> Void)?
    var onClose: (() -> Void)?

    @StateObject private var loader = VitrineMotionLoader()

    private var lead: Int {
        vitrineLeadLine(lines, ms: currentTimeMs - lyricDelayMs)
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
                .task(id: "\(artist)\n\(album)") { loader.load(artist: artist, album: album) }
                .onChange(of: cover, initial: true) { _, new in loader.use(new) }
            if let url = loader.videoURL {
                LoopingVideoView(url: url)
                    .id(url)
                    .ignoresSafeArea()
            }

            // Dim for legibility (matches SGLyricsClip's 0.25 full + 0.6 word band).
            Color.black.opacity(0.25).ignoresSafeArea()

            VStack {
                HStack {
                    Button(action: { onClose?() }) {
                        Image(systemName: "chevron.down")
                            .font(.title2).foregroundStyle(.white)
                            .padding(12).background(.ultraThinMaterial, in: Circle())
                    }
                    Spacer()
                    if loader.isLoading {
                        ProgressView().tint(.white)
                    }
                }
                .padding()

                Spacer()

                // Lyrics block: previous dimmed above, current bright, next dimmed.
                if lines.isEmpty {
                    if lyricsReady {
                        Text("No synced lyrics")
                            .foregroundStyle(.white.opacity(0.6))
                            .padding(.bottom, 120)
                    }
                } else {
                    VStack(spacing: 14) {
                        if lead > 0 {
                            Button(action: { seek(to: lines[lead - 1]) }) {
                                Text(lines[lead - 1].text)
                                    .font(.system(size: 22, weight: .semibold))
                                    .foregroundStyle(.white.opacity(0.4))
                                    .multilineTextAlignment(.center)
                            }
                        }
                        if lead >= 0 && lead < lines.count {
                            VitrineCurrentLine(
                                line: lines[lead],
                                next: lead + 1 < lines.count ? lines[lead + 1] : nil,
                                nowMs: currentTimeMs - lyricDelayMs,
                                onSeek: { seek(to: lines[lead]) }
                            )
                        } else if lead == -1, let first = lines.first {
                            Button(action: { seek(to: first) }) {
                                Text(first.text)
                                    .font(.system(size: 26, weight: .bold))
                                    .foregroundStyle(.white.opacity(0.4))
                                    .multilineTextAlignment(.center)
                            }
                        }
                    }
                    .frame(maxWidth: 560)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 120)
                }
            }
        }
    }

    private func seek(to line: VitrineLyricLine) {
        onSeek?(max(0, line.startMs + lyricDelayMs))
    }
}

/// Current line with word sweep (timed words lit directly; line-timed lines
/// swept on VitrineWordTiming's estimate — KaraokeTiming.m behavior).
private struct VitrineCurrentLine: View {
    let line: VitrineLyricLine
    let next: VitrineLyricLine?
    let nowMs: Int
    var onSeek: (() -> Void)?

    var body: some View {
        VStack(spacing: 10) {
            Button(action: { onSeek?() }) {
                wordSweptText
                    .font(.system(size: 30, weight: .bold))
                    .multilineTextAlignment(.center)
            }
            if let next {
                Text(next.text)
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.4))
                    .multilineTextAlignment(.center)
            }
        }
    }

    @ViewBuilder
    private var wordSweptText: some View {
        if let wt = line.wordTimes, !wt.isEmpty {
            Text(attributedTimed(wt, now: nowMs))
        } else {
            let gap = (next?.startMs ?? line.startMs) - line.startMs
            let est = VitrineWordTiming.estimateWords(
                line: line.text, startMs: line.startMs, gapMs: max(0, gap))
            let pieces = VitrineWordTiming.piecesOf(line.text)
            Text(attributedEstimated(pieces: pieces, times: est, now: nowMs))
        }
    }

    private func attributedTimed(_ wt: [(start: Int, end: Int, text: String)], now: Int) -> AttributedString {
        var out = AttributedString()
        for (i, w) in wt.enumerated() {
            var s = AttributedString(i + 1 < wt.count ? w.text : w.text.trimmingCharacters(in: .whitespaces))
            s.foregroundColor = now >= w.start ? .white : .white.opacity(0.45)
            out += s
        }
        return out
    }

    private func attributedEstimated(pieces: [String], times: [(start: Int, end: Int)], now: Int) -> AttributedString {
        let text = line.text
        var out = AttributedString()
        var cursor = text.startIndex
        var lit = false
        for (i, p) in pieces.enumerated() {
            guard let r = text.range(of: p, range: cursor..<text.endIndex) else { continue }
            lit = i < times.count ? now >= times[i].start : now >= line.startMs
            var s = AttributedString(String(text[cursor..<r.upperBound]))
            s.foregroundColor = lit ? .white : .white.opacity(0.45)
            out += s
            cursor = r.upperBound
        }
        var rest = AttributedString(String(text[cursor...]))
        rest.foregroundColor = lit ? .white : .white.opacity(0.45)
        out += rest
        return out
    }
}
