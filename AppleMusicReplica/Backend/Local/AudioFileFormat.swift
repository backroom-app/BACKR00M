import AVFoundation
import CoreAudioTypes
import Foundation

struct AudioFileFormat: Sendable {
    let formatID: AudioFormatID
    let formatFlags: AudioFormatFlags
    let bitsPerChannel: UInt32
    let sampleRate: Double
    let fileExtension: String
    var flacSourceBits: Int?

    var isLossless: Bool {
        [kAudioFormatFLAC, kAudioFormatAppleLossless, kAudioFormatLinearPCM].contains(formatID)
    }

    var codec: String {
        switch formatID {
        case kAudioFormatFLAC: "FLAC"
        case kAudioFormatAppleLossless: "ALAC"
        case kAudioFormatMPEGLayer3: "MP3"
        case kAudioFormatMPEG4AAC, kAudioFormatMPEG4AAC_HE, kAudioFormatMPEG4AAC_HE_V2, kAudioFormatMPEG4AAC_LD,
             kAudioFormatMPEG4AAC_ELD, kAudioFormatMPEG4AAC_ELD_SBR, kAudioFormatMPEG4AAC_ELD_V2: "AAC"
        default: fileExtension.uppercased()
        }
    }

    var bitDepth: Int? {
        let depth: Int
        switch formatID {
        case kAudioFormatAppleLossless: depth = Self.alacSourceDepth(formatFlags) ?? Int(bitsPerChannel)
        case kAudioFormatFLAC: depth = flacSourceBits ?? Int(bitsPerChannel)
        default: depth = Int(bitsPerChannel)
        }
        return depth > 0 ? depth : nil
    }

    var sampleRateText: String {
        String(format: "%.1f kHz", sampleRate / 1000)
    }

    private static func alacSourceDepth(_ flags: AudioFormatFlags) -> Int? {
        switch flags {
        case kAppleLosslessFormatFlag_16BitSourceData: 16
        case kAppleLosslessFormatFlag_20BitSourceData: 20
        case kAppleLosslessFormatFlag_24BitSourceData: 24
        case kAppleLosslessFormatFlag_32BitSourceData: 32
        default: nil
        }
    }
}

extension AudioFileFormat {
    nonisolated static func read(_ url: URL, asset: AVURLAsset? = nil) async -> AudioFileFormat? {
        let asset = asset ?? AVURLAsset(url: url)
        guard let audio = (try? await asset.loadTracks(withMediaType: .audio))?.first,
              let desc = (try? await audio.load(.formatDescriptions))?.first,
              let asbd = CMAudioFormatDescriptionGetStreamBasicDescription(desc)?.pointee else { return nil }
        var format = AudioFileFormat(formatID: asbd.mFormatID, formatFlags: asbd.mFormatFlags,
                                     bitsPerChannel: asbd.mBitsPerChannel, sampleRate: asbd.mSampleRate,
                                     fileExtension: url.pathExtension)
        if asbd.mFormatID == kAudioFormatFLAC, let data = try? Data(contentsOf: url, options: .alwaysMapped) {
            format.flacSourceBits = FLACMetadata.bitsPerSample(data)
        }
        return format
    }
}
