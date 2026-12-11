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
        while let sample = output.copyNextSampleBuffer() {
            guard let block = CMSampleBufferGetDataBuffer(sample) else { continue }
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
    static var modelURL: URL? {
        Bundle.main.url(forResource: "VocalSplit", withExtension: "mlmodelc")
    }

    static var isAvailable: Bool { modelURL != nil }

    static func vocals(of audio: StereoAudio, progress: @escaping @Sendable (Double) -> Void) async throws -> StereoAudio {
        guard let url = modelURL else { throw CleanAudioError.noModel }
        return try await Work.background(.userInitiated) {
            do {
                return try await split(audio, model: model(at: url, on: .cpuAndNeuralEngine), progress: progress)
            } catch {
                progress(0)
                return try await split(audio, model: model(at: url, on: .cpuAndGPU), progress: progress)
            }
        }
    }

    private static func model(at url: URL, on units: MLComputeUnits) throws -> MLModel {
        let configuration = MLModelConfiguration()
        configuration.computeUnits = units
        return try MLModel(contentsOf: url, configuration: configuration)
    }

    private static func split(_ audio: StereoAudio, model: MLModel, progress: @Sendable (Double) -> Void) async throws -> StereoAudio {
        typealias L = DemucsLayout
        let count = audio.count
        let fft = RealFFT(log2n: 12)
        let window = L.window()
        let starts = L.starts(count: count)
        var output = [[Float]](repeating: [Float](repeating: 0, count: count), count: 2)
        var total = [Float](repeating: 0, count: count)
        let mixInput = try MLMultiArray(shape: [1, 2, NSNumber(value: L.segment)], dataType: .float32)
        let specInput = try MLMultiArray(shape: [1, 4, NSNumber(value: L.bins), NSNumber(value: L.frames)], dataType: .float32)
        let mixStrides = mixInput.strides.map(\.intValue)
        let specStrides = specInput.strides.map(\.intValue)
        let mixPointer = mixInput.dataPointer.assumingMemoryBound(to: Float.self)
        let specPointer = specInput.dataPointer.assumingMemoryBound(to: Float.self)
        let half = L.fftSize / 2
        var frame = [Float](repeating: 0, count: L.fftSize)
        var real = [Float](repeating: 0, count: half)
        var imag = [Float](repeating: 0, count: half)
        var piece = [[Float]](repeating: [Float](repeating: 0, count: L.segment), count: 2)
        var rebuilt = [Float](repeating: 0, count: L.paddedLength)

        for (number, start) in starts.enumerated() {
            try Task.checkCancellation()
            let used = min(L.segment, count - start)
            for channel in 0..<2 {
                let source = channel == 0 ? audio.left : audio.right
                for n in 0..<L.segment {
                    let sample = n < used ? source[start + n] : 0
                    piece[channel][n] = sample
                    mixPointer[channel * mixStrides[1] + n * mixStrides[2]] = sample
                }
                for g in 0..<L.frames {
                    for n in 0..<L.fftSize {
                        frame[n] = piece[channel][L.reflected(g * L.hop + n, length: L.segment)] * window[n]
                    }
                    fft.forward(frame, real: &real, imag: &imag)
                    let realBase = (2 * channel) * specStrides[1] + g * specStrides[3]
                    let imagBase = (2 * channel + 1) * specStrides[1] + g * specStrides[3]
                    for bin in 0..<L.bins {
                        specPointer[realBase + bin * specStrides[2]] = real[bin] / L.spectrumScale
                        specPointer[imagBase + bin * specStrides[2]] = bin == 0 ? 0 : imag[bin] / L.spectrumScale
                    }
                }
            }
            let result = try await model.prediction(from: MLDictionaryFeatureProvider(dictionary: [
                "mix": MLFeatureValue(multiArray: mixInput),
                "spec": MLFeatureValue(multiArray: specInput),
            ]))
            guard let spec = result.featureValue(for: "vocalsSpec")?.multiArrayValue,
                  let wave = result.featureValue(for: "vocalsWave")?.multiArrayValue else { throw CleanAudioError.modelFailed }
            let readSpec = reader(spec)
            let readWave = reader(wave)
            let outSpec = spec.strides.map(\.intValue)
            let outWave = wave.strides.map(\.intValue)
            for channel in 0..<2 {
                for i in 0..<rebuilt.count { rebuilt[i] = 0 }
                for g in 0..<L.frames {
                    let realBase = (2 * channel) * outSpec[1] + g * outSpec[3]
                    let imagBase = (2 * channel + 1) * outSpec[1] + g * outSpec[3]
                    for bin in 0..<L.bins {
                        real[bin] = readSpec(realBase + bin * outSpec[2]) * L.spectrumScale
                        imag[bin] = bin == 0 ? 0 : readSpec(imagBase + bin * outSpec[2]) * L.spectrumScale
                    }
                    fft.inverse(real: &real, imag: &imag, into: &frame)
                    let offset = g * L.hop
                    for n in 0..<L.fftSize {
                        rebuilt[offset + n] += frame[n] * window[n]
                    }
                }
                let gain = Float(1 / L.overlapGain)
                for n in 0..<used {
                    let voice = rebuilt[L.pad + n] * gain + readWave(channel * outWave[1] + n * outWave[2])
                    let weight = L.weight(n)
                    output[channel][start + n] += voice * weight
                    if channel == 0 { total[start + n] += weight }
                }
            }
            progress(Double(number + 1) / Double(starts.count))
        }
        for channel in 0..<2 {
            for n in 0..<count where total[n] > 0 {
                output[channel][n] /= total[n]
            }
        }
        return StereoAudio(left: output[0], right: output[1])
    }

    private static func reader(_ array: MLMultiArray) -> (Int) -> Float {
        switch array.dataType {
        case .float16:
            let pointer = array.dataPointer.assumingMemoryBound(to: Float16.self)
            return { Float(pointer[$0]) }
        case .double:
            let pointer = array.dataPointer.assumingMemoryBound(to: Double.self)
            return { Float(pointer[$0]) }
        default:
            let pointer = array.dataPointer.assumingMemoryBound(to: Float.self)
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
