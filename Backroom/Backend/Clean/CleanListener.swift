import AVFoundation
import CoreMedia
import Foundation
import Speech

enum CleanListenerError: Error {
    case unavailable
    case unsupportedLocale
}

enum CleanListener {
    static let spotPad = 1.0
    static let spotGap = 0.6

    static func words(in samples: [Float], locale: Locale = Locale(identifier: "en-US")) async throws -> [HeardWord] {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("clean-listen-\(UUID().uuidString).caf")
        defer { try? FileManager.default.removeItem(at: url) }
        try CleanAudio.writePCM(samples, to: url)
        return try await words(inFile: url, locale: locale)
    }

    static func words(in samples: [Float], around fades: [CleanFade], locale: Locale = Locale(identifier: "en-US")) async throws -> [HeardWord] {
        let rate = StereoAudio.sampleRate
        let windows = CleanPlanner.merged(fades.map { CleanFade(start: max(0, $0.start - spotPad), end: $0.end + spotPad) })
        guard !windows.isEmpty else { return [] }
        var stitched: [Float] = []
        var placed: [(at: Double, window: CleanFade)] = []
        let gap = [Float](repeating: 0, count: Int(spotGap * rate))
        for window in windows {
            let from = min(samples.count, Int(window.start * rate))
            let to = min(samples.count, Int(window.end * rate))
            guard from < to else { continue }
            placed.append((Double(stitched.count) / rate, window))
            stitched += samples[from..<to]
            stitched += gap
        }
        let heard = try await words(in: stitched, locale: locale)
        return heard.compactMap { word in
            guard let spot = placed.last(where: { $0.at <= word.start + 0.001 }) else { return nil }
            let shift = spot.window.start - spot.at
            return HeardWord(text: word.text, start: word.start + shift, end: word.end + shift, confidence: word.confidence)
        }
    }

    static func words(inFile file: URL, locale: Locale) async throws -> [HeardWord] {
        guard SpeechTranscriber.isAvailable else { throw CleanListenerError.unavailable }
        let supported: Locale
        if let match = await SpeechTranscriber.supportedLocale(equivalentTo: locale) {
            supported = match
        } else if let english = await SpeechTranscriber.supportedLocale(equivalentTo: Locale(identifier: "en-US")) {
            supported = english
        } else {
            throw CleanListenerError.unsupportedLocale
        }
        let transcriber = SpeechTranscriber(
            locale: supported,
            transcriptionOptions: [],
            reportingOptions: [],
            attributeOptions: [.audioTimeRange, .transcriptionConfidence]
        )
        if let request = try await AssetInventory.assetInstallationRequest(supporting: [transcriber]) {
            try await request.downloadAndInstall()
        }
        let audioFile = try AVAudioFile(forReading: file)
        let analyzer = SpeechAnalyzer(modules: [transcriber])
        async let collected = collect(from: transcriber)
        if let last = try await analyzer.analyzeSequence(from: audioFile) {
            try await analyzer.finalizeAndFinish(through: last)
        } else {
            await analyzer.cancelAndFinishNow()
        }
        return try await collected
    }

    private static func collect(from transcriber: SpeechTranscriber) async throws -> [HeardWord] {
        var out: [HeardWord] = []
        for try await result in transcriber.results where result.isFinal {
            let text = result.text
            for run in text.runs {
                guard let range = run[AttributeScopes.SpeechAttributes.TimeRangeAttribute.self] else { continue }
                let confidence = run[AttributeScopes.SpeechAttributes.ConfidenceAttribute.self].map { Double($0) }
                let pieces = String(text[run.range].characters).split(whereSeparator: \.isWhitespace).map(String.init)
                guard !pieces.isEmpty else { continue }
                let start = range.start.seconds
                let step = max(range.duration.seconds, 0) / Double(pieces.count)
                for (index, piece) in pieces.enumerated() {
                    out.append(HeardWord(text: piece, start: start + step * Double(index),
                                         end: start + step * Double(index + 1), confidence: confidence))
                }
            }
        }
        return out
    }
}
