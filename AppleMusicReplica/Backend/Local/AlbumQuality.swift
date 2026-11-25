import AVFoundation
import CryptoKit
import Foundation

/// Audio quality of an album's own files (local / downloaded-offline only:
/// catalog previews and streams are never scanned or labelled).
struct AlbumQuality: Codable, Equatable, Sendable {
    struct Row: Codable, Equatable, Sendable {
        let title: String
        let detail: String
    }
    /// The most common per-track label ("Lossless", "Hi-Res Lossless", "MP3"…).
    let label: String
    let rows: [Row]
    var isLossless: Bool { label.hasSuffix("Lossless") }
}

@MainActor
enum AlbumQualityScanner {
    private struct Saved: Codable, Sendable {
        let signature: String
        let quality: AlbumQuality
    }

    private struct NothingToScan: Error {}

    private static let files = Store<String, Saved>(StorePolicy(
        name: "AlbumQuality",
        version: 1,
        memoryLimit: 4000,
        isFresh: { _, _ in true }
    ))

    static func cached(_ tracks: [MediaItem]) -> AlbumQuality? {
        files.cached(key(tracks)).value?.quality
    }

    nonisolated static func preload(_ albums: [[MediaItem]]) {
        let keys = albums.map { key($0) }
        Task(priority: .utility) { @MainActor in
            for key in keys {
                guard case .notReady = files.cached(key) else { continue }
                _ = try? await files.value(key, load: { _ in throw NothingToScan() })
            }
        }
    }

    /// Scan every file-backed track (in the order given) and report the
    /// majority label. Nil when no track is a readable local file.
    /// Runs off the main actor: file reads, hashing and JSON happen here.
    static func scan(_ tracks: [MediaItem], albumID: String) async -> AlbumQuality? {
        let start = CFAbsoluteTimeGetCurrent()
        let key = key(tracks)
        var source = files.cached(key).value == nil ? "disk" : "memory"
        let current = await Task.detached(priority: .userInitiated) { signature(tracks) }.value
        let saved = try? await files.value(key, load: { _ in
            source = "read"
            return try await readOffMain(tracks, signature: current)
        })
        if let saved, saved.signature == current {
            logSource(albumID, source, start)
            return saved.quality
        }
        source = "read"
        guard let fresh = try? await readOffMain(tracks, signature: current) else {
            files.invalidate(key)
            logSource(albumID, source, start)
            return nil
        }
        files.put(fresh, for: key)
        logSource(albumID, source, start)
        return fresh.quality
    }

    private static func logSource(_ albumID: String, _ source: String, _ start: CFAbsoluteTime) {
        TouchLog.log("album quality \(albumID) from \(source) \(Int((CFAbsoluteTimeGetCurrent() - start) * 1000))ms")
    }

    private static func readOffMain(_ tracks: [MediaItem], signature: String) async throws -> Saved {
        try await Task.detached(priority: .utility) {
            try await read(tracks, signature: signature)
        }.value
    }

    nonisolated private static func read(_ tracks: [MediaItem], signature: String) async throws -> Saved {
        var rows: [AlbumQuality.Row] = []
        var counts: [String: Int] = [:]
        for track in tracks {
            guard case .localFile(let url) = track.source,
                  let q = await quality(of: url) else { continue }
            rows.append(.init(title: track.title, detail: q.detail))
            counts[q.label, default: 0] += 1
        }
        // Most common wins; a tie goes to the better label (Hi-Res > Lossless > lossy).
        let rank = ["Hi-Res Lossless": 2, "Lossless": 1]
        guard let best = counts.max(by: {
            ($0.value, rank[$0.key] ?? 0) < ($1.value, rank[$1.key] ?? 0)
        }) else { throw NothingToScan() }
        return Saved(signature: signature, quality: AlbumQuality(label: best.key, rows: rows))
    }

    nonisolated private static func key(_ tracks: [MediaItem]) -> String {
        let text = tracks.map { track in
            "\(track.id)|\(track.dateAdded?.timeIntervalSince1970 ?? 0)|\(track.duration ?? 0)"
        }.sorted().joined(separator: "\n")
        return digest(text)
    }

    nonisolated private static func signature(_ tracks: [MediaItem]) -> String {
        let text = tracks.map { track -> String in
            guard case .localFile(let url) = track.source else { return "-" }
            return stamp(url)
        }.sorted().joined(separator: "\n")
        return digest(text)
    }

    nonisolated private static func digest(_ text: String) -> String {
        SHA256.hash(data: Data(text.utf8)).map { String(format: "%02x", $0) }.joined()
    }

    nonisolated private static func stamp(_ url: URL) -> String {
        let values = try? url.resourceValues(forKeys: [.contentModificationDateKey, .fileSizeKey])
        let modified = values?.contentModificationDate?.timeIntervalSince1970 ?? 0
        return "\(DatabaseStore.canonicalOverrideKey(url.path))|\(modified)|\(values?.fileSize ?? 0)"
    }

    nonisolated private static func quality(of url: URL) async -> (label: String, detail: String)? {
        let asset = AVURLAsset(url: url)
        guard let audio = (try? await asset.loadTracks(withMediaType: .audio))?.first,
              let desc = (try? await audio.load(.formatDescriptions))?.first,
              let asbd = CMAudioFormatDescriptionGetStreamBasicDescription(desc)?.pointee else { return nil }
        let rate = asbd.mSampleRate
        let kHz = String(format: "%.1f kHz", rate / 1000)
        let result: (String, String)
        switch asbd.mFormatID {
        case kAudioFormatFLAC, kAudioFormatAppleLossless, kAudioFormatLinearPCM:
            let name = asbd.mFormatID == kAudioFormatFLAC ? "FLAC"
                : asbd.mFormatID == kAudioFormatAppleLossless ? "ALAC" : url.pathExtension.uppercased()
            // ALAC keeps its source depth in the format flags, not mBitsPerChannel.
            var depth = Int(asbd.mBitsPerChannel)
            if asbd.mFormatID == kAudioFormatAppleLossless {
                depth = [1: 16, 2: 20, 3: 24, 4: 32][Int(asbd.mFormatFlags)] ?? depth
            }
            let hiRes = rate > 48_000 || depth > 16
            result = (hiRes ? "Hi-Res Lossless" : "Lossless",
                      "\(name) · \(kHz)" + (depth > 0 ? " · \(depth)-bit" : ""))
        default:
            let codec = asbd.mFormatID == kAudioFormatMPEGLayer3 ? "MP3"
                : asbd.mFormatID == kAudioFormatMPEG4AAC ? "AAC" : url.pathExtension.uppercased()
            var detail = "\(codec) · \(kHz)"
            let seconds = (try? await asset.load(.duration).seconds) ?? 0
            if let size = (try? url.resourceValues(forKeys: [.fileSizeKey]))?.fileSize, seconds > 0.5 {
                detail += " · \(Int((Double(size) * 8 / seconds / 1000).rounded())) kbps"
            }
            result = (codec, detail)
        }
        return result
    }
}
