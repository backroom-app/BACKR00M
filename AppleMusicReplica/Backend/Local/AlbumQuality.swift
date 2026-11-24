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

enum AlbumQualityScanner {
    private final class Store: @unchecked Sendable {
        let lock = NSLock()
        var albums: [String: AlbumQuality] = [:]
        var loaded = false
    }
    private static let store = Store()
    private static let storeURL: URL = FileManager.default
        .urls(for: .cachesDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("album-quality.json")

    /// Lookup for first paint, safe on the main actor: answers only from what
    /// is already in memory (nil until the first scan has loaded the file).
    static func cached(_ tracks: [MediaItem]) -> AlbumQuality? {
        let key = signature(tracks)
        store.lock.lock(); defer { store.lock.unlock() }
        guard store.loaded else { return nil }
        return store.albums[key]
    }

    /// Scan every file-backed track (in the order given) and report the
    /// majority label. Nil when no track is a readable local file.
    /// Runs off the main actor: file reads, hashing and JSON happen here.
    static func scan(_ tracks: [MediaItem]) async -> AlbumQuality? {
        loadIfNeeded()
        let key = signature(tracks)
        store.lock.lock()
        let hit = store.albums[key]
        store.lock.unlock()
        if let hit { return hit }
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
        }) else { return nil }
        let result = AlbumQuality(label: best.key, rows: rows)
        save(adding: result, for: key)
        return result
    }

    private static func signature(_ tracks: [MediaItem]) -> String {
        let text = tracks.map { track -> String in
            guard case .localFile(let url) = track.source else { return "-" }
            return stamp(url)
        }.joined(separator: "\n")
        return SHA256.hash(data: Data(text.utf8)).map { String(format: "%02x", $0) }.joined()
    }

    private static func stamp(_ url: URL) -> String {
        let modified = (try? url.resourceValues(forKeys: [.contentModificationDateKey]))?
            .contentModificationDate?.timeIntervalSince1970 ?? 0
        return "\(url.path)|\(modified)"
    }

    private static func loadIfNeeded() {
        store.lock.lock(); defer { store.lock.unlock() }
        guard !store.loaded else { return }
        store.loaded = true
        guard let data = try? Data(contentsOf: storeURL),
              let decoded = try? JSONDecoder().decode([String: AlbumQuality].self, from: data) else { return }
        store.albums = decoded
    }

    private static func save(adding result: AlbumQuality, for key: String) {
        store.lock.lock()
        store.albums[key] = result
        let snapshot = store.albums
        store.lock.unlock()
        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        try? data.write(to: storeURL, options: .atomic)
    }

    private static func quality(of url: URL) async -> (label: String, detail: String)? {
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
