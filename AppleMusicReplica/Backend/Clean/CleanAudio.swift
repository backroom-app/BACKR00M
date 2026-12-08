import AVFoundation
import Accelerate
import CoreML
import Foundation

struct StereoAudio: Sendable {
    var left: [Float]
    var right: [Float]
    static let sampleRate: Double = 44100

    var count: Int { min(left.count, right.count) }
    var seconds: Double { Double(count) / Self.sampleRate }

    var mono: [Float] {
        vDSP.multiply(Float(0.5), vDSP.add(left.prefix(count), right.prefix(count)))
    }
}

enum CleanAudioError: Error {
    case unreadable
    case noModel
    case modelFailed
}

enum CleanAudio {
    static func read(_ url: URL) async throws -> StereoAudio {
        let asset = AVURLAsset(url: url)
        let bytes = try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize
        guard let seconds = try? await asset.load(.duration).seconds,
              SoundMatchLimits.shouldDecode(seconds: seconds, bytes: bytes),
              let track = try? await asset.loadTracks(withMediaType: .audio).first,
              let reader = try? AVAssetReader(asset: asset) else { throw CleanAudioError.unreadable }
        let output = AVAssetReaderTrackOutput(track: track, outputSettings: [
            AVFormatIDKey: kAudioFormatLinearPCM,
            AVSampleRateKey: StereoAudio.sampleRate,
            AVNumberOfChannelsKey: 2,
            AVLinearPCMBitDepthKey: 32,
            AVLinearPCMIsFloatKey: true,
            AVLinearPCMIsNonInterleaved: false,
            AVLinearPCMIsBigEndianKey: false,
            AVSampleRateConverterAlgorithmKey: AVSampleRateConverterAlgorithm_Normal,
        ])
        guard reader.canAdd(output) else { throw CleanAudioError.unreadable }
        reader.add(output)
        guard reader.startReading() else { throw CleanAudioError.unreadable }
        let expected = Int(seconds * StereoAudio.sampleRate) + 1
        var left: [Float] = [], right: [Float] = []
        left.reserveCapacity(expected)
        right.reserveCapacity(expected)
        while let sample = output.copyNextSampleBuffer(), let block = CMSampleBufferGetDataBuffer(sample) {
            let frames = CMBlockBufferGetDataLength(block) / 8
            guard frames > 0 else { continue }
            var interleaved = [Float](repeating: 0, count: frames * 2)
            let copied = interleaved.withUnsafeMutableBytes {
                CMBlockBufferCopyDataBytes(block, atOffset: 0, dataLength: frames * 8, destination: $0.baseAddress!)
            }
            guard copied == noErr else { throw CleanAudioError.unreadable }
            for i in 0..<frames {
                left.append(interleaved[2 * i])
                right.append(interleaved[2 * i + 1])
            }
        }
        guard reader.status == .completed, !left.isEmpty else { throw CleanAudioError.unreadable }
        return StereoAudio(left: left, right: right)
    }

    static func writeAAC(_ audio: StereoAudio, to url: URL) throws {
        try? FileManager.default.removeItem(at: url)
        let settings: [String: Any] = [
            AVFormatIDKey: kAudioFormatMPEG4AAC,
            AVSampleRateKey: StereoAudio.sampleRate,
            AVNumberOfChannelsKey: 2,
            AVEncoderBitRateKey: 256_000,
        ]
        let file = try AVAudioFile(forWriting: url, settings: settings, commonFormat: .pcmFormatFloat32, interleaved: false)
        try write(channels: [audio.left, audio.right], count: audio.count, to: file)
    }

    static func writePCM(_ samples: [Float], to url: URL) throws {
        try? FileManager.default.removeItem(at: url)
        let settings: [String: Any] = [
            AVFormatIDKey: kAudioFormatLinearPCM,
            AVSampleRateKey: StereoAudio.sampleRate,
            AVNumberOfChannelsKey: 1,
            AVLinearPCMBitDepthKey: 32,
            AVLinearPCMIsFloatKey: true,
            AVLinearPCMIsNonInterleaved: true,
        ]
        let file = try AVAudioFile(forWriting: url, settings: settings, commonFormat: .pcmFormatFloat32, interleaved: false)
        try write(channels: [samples], count: samples.count, to: file)
    }

    private static func write(channels: [[Float]], count: Int, to file: AVAudioFile) throws {
        let block = 1 << 16
        guard let buffer = AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: AVAudioFrameCount(block)),
              let data = buffer.floatChannelData else { throw CleanAudioError.unreadable }
        var start = 0
        while start < count {
            let length = min(block, count - start)
            for (index, channel) in channels.enumerated() where index < Int(file.processingFormat.channelCount) {
                channel.withUnsafeBufferPointer { source in
                    data[index].update(from: source.baseAddress! + start, count: length)
                }
            }
            buffer.frameLength = AVAudioFrameCount(length)
            try file.write(from: buffer)
            start += length
        }
    }
}

final class RealFFT: @unchecked Sendable {
    let size: Int
    private let log2n: vDSP_Length
    private let setup: FFTSetup

    init(log2n: Int) {
        self.log2n = vDSP_Length(log2n)
        size = 1 << log2n
        setup = vDSP_create_fftsetup(vDSP_Length(log2n), FFTRadix(kFFTRadix2))!
    }

    deinit { vDSP_destroy_fftsetup(setup) }

    func forward(_ frame: [Float], real: inout [Float], imag: inout [Float]) {
        let half = size / 2
        real.withUnsafeMutableBufferPointer { re in
            imag.withUnsafeMutableBufferPointer { im in
                var split = DSPSplitComplex(realp: re.baseAddress!, imagp: im.baseAddress!)
                frame.withUnsafeBufferPointer { input in
                    input.baseAddress!.withMemoryRebound(to: DSPComplex.self, capacity: half) {
                        vDSP_ctoz($0, 2, &split, 1, vDSP_Length(half))
                    }
                }
                vDSP_fft_zrip(setup, &split, 1, log2n, FFTDirection(FFT_FORWARD))
            }
        }
    }

    func inverse(real: inout [Float], imag: inout [Float], into frame: inout [Float]) {
        let half = size / 2
        real.withUnsafeMutableBufferPointer { re in
            imag.withUnsafeMutableBufferPointer { im in
                var split = DSPSplitComplex(realp: re.baseAddress!, imagp: im.baseAddress!)
                vDSP_fft_zrip(setup, &split, 1, log2n, FFTDirection(FFT_INVERSE))
                frame.withUnsafeMutableBufferPointer { output in
                    output.baseAddress!.withMemoryRebound(to: DSPComplex.self, capacity: half) {
                        vDSP_ztoc(&split, 1, $0, 2, vDSP_Length(half))
                    }
                }
            }
        }
        var scale = 1 / Float(2 * size)
        frame.withUnsafeMutableBufferPointer { output in
            vDSP_vsmul(output.baseAddress!, 1, &scale, output.baseAddress!, 1, vDSP_Length(output.count))
        }
    }
}

enum VocalSplitter {
    static let fftSize = 4096
    static let hop = 1024
    static let bins = 2049
    static let modelFrames = 256
    static let context = 32

    static var modelURL: URL? {
        Bundle.main.url(forResource: "VocalSplit", withExtension: "mlmodelc")
    }

    static var isAvailable: Bool { modelURL != nil }

    static func vocals(of audio: StereoAudio, progress: @escaping @Sendable (Double) -> Void) async throws -> StereoAudio {
        guard let url = modelURL else { throw CleanAudioError.noModel }
        return try await Work.background(.userInitiated) {
            let configuration = MLModelConfiguration()
            configuration.computeUnits = .all
            let model = try MLModel(contentsOf: url, configuration: configuration)
            return try await split(audio, model: model, progress: progress)
        }
    }

    private static func split(_ audio: StereoAudio, model: MLModel, progress: @Sendable (Double) -> Void) async throws -> StereoAudio {
        let count = audio.count
        let fft = RealFFT(log2n: 12)
        let window = vDSP.window(ofType: Float.self, usingSequence: .hanningDenormalized, count: fftSize, isHalfWindow: false)
        let squared = vDSP.multiply(window, window)
        let half = fftSize / 2
        let totalFrames = count / hop + 1
        let keep = modelFrames - 2 * context
        let chunks = max(1, (totalFrames + keep - 1) / keep)
        let channels = [audio.left, audio.right]
        var output = [[Float]](repeating: [Float](repeating: 0, count: count + fftSize), count: 2)
        var norm = [Float](repeating: 0, count: count + fftSize)
        let input = try MLMultiArray(shape: [1, 2, NSNumber(value: bins), NSNumber(value: modelFrames)], dataType: .float32)
        let strides = input.strides.map(\.intValue)
        var real = [[Float]](repeating: [Float](repeating: 0, count: half), count: 2 * modelFrames)
        var imag = real
        var frame = [Float](repeating: 0, count: fftSize)
        var spectrumReal = [Float](repeating: 0, count: half)
        var spectrumImag = [Float](repeating: 0, count: half)

        for chunk in 0..<chunks {
            try Task.checkCancellation()
            let first = chunk * keep - context
            let pointer = input.dataPointer.assumingMemoryBound(to: Float.self)
            for slot in 0..<modelFrames {
                let index = first + slot
                for channel in 0..<2 {
                    let store = channel * modelFrames + slot
                    let start = index * hop - half
                    for n in 0..<fftSize {
                        let sample = start + n
                        frame[n] = (index >= 0 && index < totalFrames && sample >= 0 && sample < count) ? channels[channel][sample] * window[n] : 0
                    }
                    fft.forward(frame, real: &spectrumReal, imag: &spectrumImag)
                    real[store] = spectrumReal
                    imag[store] = spectrumImag
                    for bin in 0..<bins {
                        let magnitude: Float
                        if bin == 0 {
                            magnitude = abs(spectrumReal[0]) / 2
                        } else if bin == half {
                            magnitude = abs(spectrumImag[0]) / 2
                        } else {
                            magnitude = (spectrumReal[bin] * spectrumReal[bin] + spectrumImag[bin] * spectrumImag[bin]).squareRoot() / 2
                        }
                        pointer[channel * strides[1] + bin * strides[2] + slot * strides[3]] = magnitude
                    }
                }
            }
            let result = try await model.prediction(from: MLDictionaryFeatureProvider(dictionary: ["mix": MLFeatureValue(multiArray: input)]))
            guard let mask = result.featureValue(for: "mask")?.multiArrayValue else { throw CleanAudioError.modelFailed }
            let maskStrides = mask.strides.map(\.intValue)
            let read = maskReader(mask)
            for slot in context..<(context + keep) {
                let index = first + slot
                guard index >= 0, index < totalFrames else { continue }
                for channel in 0..<2 {
                    let store = channel * modelFrames + slot
                    var re = real[store]
                    var im = imag[store]
                    func gain(_ bin: Int) -> Float {
                        min(max(read(channel * maskStrides[1] + bin * maskStrides[2] + slot * maskStrides[3]), 0), 1)
                    }
                    re[0] *= gain(0)
                    im[0] *= gain(half)
                    for bin in 1..<half {
                        let g = gain(bin)
                        re[bin] *= g
                        im[bin] *= g
                    }
                    fft.inverse(real: &re, imag: &im, into: &frame)
                    let start = index * hop - half
                    for n in 0..<fftSize {
                        let sample = start + n
                        guard sample >= 0, sample < count else { continue }
                        output[channel][sample] += frame[n] * window[n]
                        if channel == 0 { norm[sample] += squared[n] }
                    }
                }
            }
            progress(Double(chunk + 1) / Double(chunks))
        }
        for channel in 0..<2 {
            for sample in 0..<count where norm[sample] > 1e-6 {
                output[channel][sample] /= norm[sample]
            }
        }
        return StereoAudio(left: Array(output[0].prefix(count)), right: Array(output[1].prefix(count)))
    }

    private static func maskReader(_ mask: MLMultiArray) -> (Int) -> Float {
        switch mask.dataType {
        case .float16:
            let pointer = mask.dataPointer.assumingMemoryBound(to: Float16.self)
            return { Float(pointer[$0]) }
        case .double:
            let pointer = mask.dataPointer.assumingMemoryBound(to: Double.self)
            return { Float(pointer[$0]) }
        default:
            let pointer = mask.dataPointer.assumingMemoryBound(to: Float.self)
            return { pointer[$0] }
        }
    }
}

enum CleanMixer {
    static let ramp = 0.03

    static func vocalGain(count: Int, fades: [CleanFade], sampleRate: Double = StereoAudio.sampleRate) -> [Float] {
        var gain = [Float](repeating: 1, count: count)
        let rampSamples = max(1, Int(ramp * sampleRate))
        for fade in fades {
            let start = Int(fade.start * sampleRate)
            let end = Int(fade.end * sampleRate)
            let from = max(0, start - rampSamples)
            let to = min(count, end + rampSamples)
            guard from < to else { continue }
            for sample in from..<to {
                let value: Float
                if sample < start {
                    value = Float(start - sample) / Float(rampSamples)
                } else if sample > end {
                    value = Float(sample - end) / Float(rampSamples)
                } else {
                    value = 0
                }
                gain[sample] = min(gain[sample], value)
            }
        }
        return gain
    }

    static func render(mix: StereoAudio, vocals: StereoAudio, fades: [CleanFade]) -> StereoAudio {
        let count = min(mix.count, vocals.count)
        let gain = vocalGain(count: count, fades: fades)
        var cut = [Float](repeating: 0, count: count)
        vDSP.subtract([Float](repeating: 1, count: count), gain, result: &cut)
        func channel(_ m: [Float], _ v: [Float]) -> [Float] {
            var removed = [Float](repeating: 0, count: count)
            vDSP.multiply(v.prefix(count), cut, result: &removed)
            var out = [Float](repeating: 0, count: count)
            vDSP.subtract(m.prefix(count), removed, result: &out)
            return out
        }
        return StereoAudio(left: channel(mix.left, vocals.left), right: channel(mix.right, vocals.right))
    }
}

extension CleanPrint {
    static func make(_ audio: StereoAudio) -> CleanPrint {
        let mono = audio.mono
        let rate = StereoAudio.sampleRate
        let envelopeHop = Int(envelopeSeconds * rate)
        var envelope: [UInt8] = []
        envelope.reserveCapacity(mono.count / envelopeHop + 1)
        mono.withUnsafeBufferPointer { samples in
            var start = 0
            while start + envelopeHop <= samples.count {
                let rms = vDSP.rootMeanSquare(UnsafeBufferPointer(rebasing: samples[start..<(start + envelopeHop)]))
                envelope.append(level(20 * log10(Double(rms) + 1e-9)))
                start += envelopeHop
            }
        }
        let fft = RealFFT(log2n: 12)
        let size = fft.size
        let window = vDSP.window(ofType: Float.self, usingSequence: .hanningDenormalized, count: size, isHalfWindow: false)
        let bandHop = Int(bandSeconds * rate)
        let edges = (0...bandCount).map { index -> Int in
            let hz = 60 * pow(12000.0 / 60, Double(index) / Double(bandCount))
            return max(1, min(size / 2 - 1, Int(hz / rate * Double(size))))
        }
        var bands: [UInt8] = []
        var real = [Float](repeating: 0, count: size / 2)
        var imag = real
        var start = 0
        while start + size <= mono.count {
            let frame = vDSP.multiply(mono[start..<(start + size)], window)
            fft.forward(frame, real: &real, imag: &imag)
            for band in 0..<bandCount {
                var energy: Float = 0
                for bin in edges[band]..<max(edges[band] + 1, edges[band + 1]) {
                    energy += real[bin] * real[bin] + imag[bin] * imag[bin]
                }
                let db = 10 * log10(Double(energy) / Double(size * size) + 1e-12)
                bands.append(level(db))
            }
            start += bandHop
        }
        return CleanPrint(length: audio.seconds, envelope: envelope, bands: bands)
    }
}
