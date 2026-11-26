import AVFoundation
import CryptoKit
import Foundation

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
        let label: String
        let details: [String: String]
    }

    nonisolated private static func quality(_ saved: Saved, for tracks: [MediaItem]) -> AlbumQuality {
        AlbumQuality(label: saved.label, rows: tracks.compactMap { track in
            saved.details[DatabaseStore.overrideKey(for: track)].map { AlbumQuality.Row(title: track.title, detail: $0) }
        })
    }

    private struct NothingToScan: Error {}

    private static let files = Store<String, Saved>(StorePolicy(
        name: "AlbumQuality",
        version: 5,
        memoryLimit: 4000,
        isFresh: { _, _ in true },
        discardAfter: .infinity
    ))

    static func cached(_ tracks: [MediaItem]) -> AlbumQuality? {
        files.cached(key(tracks)).value.map { quality($0, for: tracks) }
    }

    nonisolated static func preload(_ albums: [[MediaItem]]) async {
        await warm(albums.filter { $0.contains { $0.source.isLocalFile } }.map { key($0) })
    }

    private static func warm(_ keys: [String]) async {
        for key in keys {
            guard case .notReady = files.peek(key) else { continue }
            await files.restore(key)
        }
    }

    static func scan(_ tracks: [MediaItem], albumID: String) async -> AlbumQuality? {
        let start = CFAbsoluteTimeGetCurrent()
        let key = key(tracks)
        var source = files.peek(key).value == nil ? "disk" : "memory"
        defer { TouchLog.log("album quality \(albumID) from \(source) \(Int((CFAbsoluteTimeGetCurrent() - start) * 1000))ms") }
        let current = await Work.background { signature(tracks) }
        if let saved = await files.restore(key), saved.signature == current {
            return quality(saved, for: tracks)
        }
        source = "read"
        let token = Activity.begin(.cache, "AlbumQuality", .text(tracks.first?.albumTitle ?? albumID))
        guard let fresh = try? await readOffMain(tracks, signature: current) else {
            Activity.end(token, detail: "No result")
            files.invalidate(key)
            return nil
        }
        Activity.end(token)
        files.put(fresh, for: key)
        return quality(fresh, for: tracks)
    }

    private static func readOffMain(_ tracks: [MediaItem], signature: String) async throws -> Saved {
        try await Work.background(.utility) {
            try await read(tracks, signature: signature)
        }
    }

    nonisolated private static func read(_ tracks: [MediaItem], signature: String) async throws -> Saved {
        var details: [String: String] = [:]
        var counts: [String: Int] = [:]
        for track in tracks {
            guard case .localFile(let url) = track.source,
                  let q = await quality(of: url) else { continue }
            details[DatabaseStore.overrideKey(for: track)] = q.detail
            counts[q.label, default: 0] += 1
        }
        guard let best = majorityLabel(counts) else { throw NothingToScan() }
        return Saved(signature: signature, label: best, details: details)
    }

    nonisolated static func majorityLabel(_ counts: [String: Int]) -> String? {
        let rank = ["Hi-Res Lossless": 2, "Lossless": 1]
        return counts.max(by: {
            ($0.value, rank[$0.key] ?? 0, $1.key) < ($1.value, rank[$1.key] ?? 0, $0.key)
        })?.key
    }

    nonisolated static func key(_ tracks: [MediaItem]) -> String {
        digest(tracks.map { track in
            "\(DatabaseStore.overrideKey(for: track))|\(track.dateAdded?.timeIntervalSince1970 ?? 0)|\(track.duration ?? 0)"
        })
    }

    nonisolated private static func signature(_ tracks: [MediaItem]) -> String {
        digest(tracks.map { track -> String in
            guard case .localFile(let url) = track.source else { return "-" }
            return stamp(url)
        })
    }

    nonisolated private static func digest(_ lines: [String]) -> String {
        let text = lines.sorted().joined(separator: "\n")
        return SHA256.hash(data: Data(text.utf8)).map { String(format: "%02x", $0) }.joined()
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
        var format = AudioFileFormat(formatID: asbd.mFormatID, formatFlags: asbd.mFormatFlags,
                                     bitsPerChannel: asbd.mBitsPerChannel, sampleRate: asbd.mSampleRate,
                                     fileExtension: url.pathExtension)
        if asbd.mFormatID == kAudioFormatFLAC, let data = try? Data(contentsOf: url, options: .alwaysMapped) {
            format.flacSourceBits = FLACMetadata.bitsPerSample(data)
        }
        if format.isLossless {
            let depth = format.bitDepth
            return (losslessLabel(sampleRate: format.sampleRate, bitDepth: depth ?? 0),
                    "\(format.codec) · \(format.sampleRateText)" + (depth.map { " · \($0)-bit" } ?? ""))
        }
        var detail = "\(format.codec) · \(format.sampleRateText)"
        let seconds = (try? await asset.load(.duration).seconds) ?? 0
        if let size = (try? url.resourceValues(forKeys: [.fileSizeKey]))?.fileSize, seconds > 0.5 {
            detail += " · \(Int((Double(size) * 8 / seconds / 1000).rounded())) kbps"
        }
        return (format.codec, detail)
    }

    nonisolated static func losslessLabel(sampleRate: Double, bitDepth: Int) -> String {
        sampleRate > 48_000 ? "Hi-Res Lossless" : "Lossless"
    }
}
