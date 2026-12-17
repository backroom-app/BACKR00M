import Foundation

enum LoudnessBars {
    static let count = 5
    static let step = 0.1
    static let reach = 0.5

    static func level(in loudness: [Float], secondsPerSample: Double, at time: Double) -> Double {
        guard !loudness.isEmpty, secondsPerSample > 0 else { return 0 }
        let index = max(0, time / secondsPerSample)
        let last = loudness.count - 1
        let first = min(Int(index), last)
        let next = min(first + 1, last)
        let blend = first == last ? 0 : index - Double(first)
        return Double(loudness[first]) * (1 - blend) + Double(loudness[next]) * blend
    }

    static func bands(low: [Float], mid: [Float], high: [Float], secondsPerSample: Double, at time: Double) -> [Double] {
        let bass = level(in: low, secondsPerSample: secondsPerSample, at: time)
        let middle = level(in: mid, secondsPerSample: secondsPerSample, at: time)
        let treble = level(in: high, secondsPerSample: secondsPerSample, at: time)
        return [bass, (bass + middle) / 2, middle, (middle + treble) / 2, treble]
    }

    static func playhead(clock: Double, stampedAt: Date, now: Date, playing: Bool, rate: Double) -> Double {
        guard playing else { return clock }
        return clock + min(max(now.timeIntervalSince(stampedAt), 0), reach) * rate
    }
}

#if canImport(AVFoundation)
import Combine

@MainActor
final class SongLoudness: ObservableObject {
    static let shared = SongLoudness()

    @Published private(set) var envelope: AudioEnvelope?
    private(set) var trackID: String?
    private var source: URL?
    private var wanted = false
    private var task: Task<Void, Never>?

    func want() {
        wanted = true
        load()
    }

    func follow(_ id: String, playing url: URL) {
        if id != trackID {
            task?.cancel()
            task = nil
            envelope = nil
            trackID = id
        }
        if envelope == nil { source = url }
        load()
    }

    func saved(_ id: String, at file: URL) {
        guard id == trackID, envelope == nil else { return }
        source = file
        task?.cancel()
        task = nil
        load()
    }

    func clear() {
        task?.cancel()
        task = nil
        trackID = nil
        source = nil
        envelope = nil
    }

    func waveform(for id: String) -> [Float]? {
        guard id == trackID, let bars = envelope?.waveformBars, !bars.isEmpty else { return nil }
        return bars
    }

    func bars(at time: Double) -> [Double]? {
        guard let envelope, !envelope.low.isEmpty else { return nil }
        return LoudnessBars.bands(low: envelope.low, mid: envelope.mid, high: envelope.high,
                                  secondsPerSample: envelope.secondsPerSample, at: time)
    }

    private func load() {
        guard wanted, envelope == nil, task == nil, let id = trackID, let url = source else { return }
        task = Task { [weak self] in
            let file = url.isFileURL ? url : await PreloadStore.fileURLInBackground(for: id)
            var found: AudioEnvelope?
            if let file { found = await AudioEnvelope.load(url: file) }
            guard let self, !Task.isCancelled, self.trackID == id else { return }
            self.task = nil
            if let found { self.envelope = found }
        }
    }
}
#endif
