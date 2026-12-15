import AVFoundation
import CoreMedia
import Foundation

struct AudioSpecs: Codable, Sendable {
    var formatName: String = "—"
    var sampleRateHz: Double?
    var bitDepth: Int?
    var channels: Int?
    var fileSizeBytes: Int64?
    var estimatedBitrateKbps: Int?
    var peakDB: Float?
    var rmsDB: Float?
    var filePath: String?
    var source: String?

    @MainActor private static let read = Store<String, AudioSpecs>(StorePolicy(
        name: "AudioSpecs",
        version: 1,
        memoryLimit: 200,
        isFresh: { _, _ in true },
        persistence: .memory
    ))

    @MainActor static func key(for track: MediaItem) -> String {
        if let played = PlayedSources.of(track.id) { return "played|\(track.id)|\(played.address.absoluteString)" }
        let length = track.duration.map { "\($0)" } ?? "-"
        switch track.source {
        case .localFile(let url):
            return "file|\(SameRecording.fileStamp(track.id))|\(url.path)|\(length)"
        case .catalogTrack(let provider, let trackID, let streamURL):
            return "catalog|\(provider)|\(trackID)|\(streamURL.absoluteString)"
        case .moduleTrack(let moduleID, let trackID):
            return "module|\(moduleID)|\(trackID)"
        case .createTrack(let trackID):
            return "create|\(trackID)"
        }
    }

    @MainActor static func cached(for track: MediaItem) -> AudioSpecs? {
        read.peek(key(for: track)).value
    }

    @MainActor static func load(for track: MediaItem) async {
        let key = key(for: track)
        guard read.peek(key).value == nil else { return }
        let specs = await inspect(track)
        read.put(specs, for: key)
    }

    @MainActor private static func inspect(_ track: MediaItem) async -> AudioSpecs {
        let played = PlayedSources.of(track.id)
        var out = AudioSpecs()
        out.source = played?.label
        if let played, !track.source.isLocalFile {
            if played.kind == .file {
                var saved = track
                saved.source = .localFile(fileURL: played.address)
                var file = await inspect(saved)
                file.source = played.label
                return file
            }
            let ext = played.address.pathExtension.uppercased()
            out.formatName = ext.isEmpty ? "\(played.label) Stream" : "\(played.label) Stream (\(ext))"
            out.filePath = played.address.host
            return out
        }
        switch track.source {
        case .localFile(let url):
            out.filePath = url.path
            out.formatName = url.pathExtension.uppercased()
            let vals = try? url.resourceValues(forKeys: [.fileSizeKey])
            if let fsize = vals?.fileSize {
                out.fileSizeBytes = Int64(fsize)
            }
            let asset = AVURLAsset(url: url)
            let dur = (try? await asset.load(.duration).seconds) ?? track.duration ?? 0
            if let fsize = out.fileSizeBytes, dur > 0.5 {
                out.estimatedBitrateKbps = Int((Double(fsize) * 8.0 / dur / 1000.0).rounded())
            }
            if let audioTrack = (try? await asset.loadTracks(withMediaType: .audio))?.first,
               let descs = try? await audioTrack.load(.formatDescriptions),
               let firstDesc = descs.first,
               let asbd = CMAudioFormatDescriptionGetStreamBasicDescription(firstDesc)?.pointee {
                out.sampleRateHz = asbd.mSampleRate
                out.channels = Int(asbd.mChannelsPerFrame)
                if asbd.mBitsPerChannel > 0 {
                    out.bitDepth = Int(asbd.mBitsPerChannel)
                }
            }
            if let env = await AudioEnvelope.load(url: url) {
                if env.rawPeak > 0 {
                    out.peakDB = 20.0 * log10(env.rawPeak)
                }
                if env.rawRMS > 0 {
                    out.rmsDB = 20.0 * log10(env.rawRMS)
                }
            }
        case .catalogTrack(let provider, _, let streamURL):
            out.formatName = "\(provider.uppercased()) Stream (\(streamURL.pathExtension.uppercased()))"
            out.filePath = streamURL.absoluteString
        case .moduleTrack(let moduleID, let trackID):
            out.formatName = "Module (\(moduleID))"
            out.filePath = trackID
        case .createTrack(let trackID):
            out.formatName = "Create upload"
            out.filePath = trackID
        }
        return out
    }
}
