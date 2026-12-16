import Foundation
import NaturalLanguage
import Translation

@MainActor
enum LyricTranslation {
    struct Extra: Codable, Sendable, Equatable {
        var translation: [String?]
        var romanized: [String?]

        var isEmpty: Bool { !translation.contains { $0 != nil } && !romanized.contains { $0 != nil } }
    }

    private static let store = Store<String, Extra>(StorePolicy(
        name: "LyricTranslations",
        version: 1,
        memoryLimit: 40,
        isFresh: { extra, age in !extra.isEmpty || age < 30 * 60 },
        shouldSave: { !$0.isEmpty }
    ))

    static var target: String {
        LyricLineAlign.language(Locale.preferredLanguages.first) ?? "en"
    }

    static func annotated(_ lyrics: Lyrics, for track: MediaItem) async -> Lyrics? {
        let settings = ModSettings.shared
        let translate = settings.translateLyrics, romanize = settings.romanizeLyrics
        guard translate || romanize else { return nil }
        let texts = lyrics.lines.map(\.text)
        let target = target
        let key = [track.id, target, translate ? "t" : "", romanize ? "r" : "", Hashing.sha256Hex(texts.joined(separator: "\n"))].joined(separator: "|")
        guard let extra = try? await store.value(key, load: { _ in
            await resolve(texts, already: lyrics.lines.map(\.translation), target: target, translate: translate, romanize: romanize)
        }), !extra.isEmpty else { return nil }
        var marked = lyrics
        marked.lines = zip(lyrics.lines, zip(extra.translation, extra.romanized)).map { line, found in
            var copy = line
            if copy.translation == nil { copy.translation = found.0 }
            copy.romanized = found.1
            return copy
        }
        return marked
    }

    private static func resolve(_ texts: [String], already: [String?], target: String,
                                translate: Bool, romanize: Bool) async -> Extra {
        var extra = Extra(translation: Array(repeating: nil, count: texts.count), romanized: Array(repeating: nil, count: texts.count))
        var language = recognized(texts)
        if translate, !already.contains(where: { $0 != nil }), !LyricLineAlign.sameLanguage(language, target) {
            let ask = LyricLineAlign.ask(texts)
            if !ask.lines.isEmpty {
                let reply = await ModuleRegistry.shared.translatedLines(ask.lines, to: target, from: language)
                if let from = reply?.from { language = LyricLineAlign.language(from) ?? language }
                var lines = LyricLineAlign.sameLanguage(language, target) ? nil : LyricLineAlign.answer(reply?.lines, to: ask)
                if lines == nil, !LyricLineAlign.sameLanguage(language, target) {
                    lines = LyricLineAlign.answer(await onDevice(ask.lines, from: language, to: target), to: ask)
                }
                if let lines { extra.translation = lines }
            }
        }
        if romanize {
            let ask = LyricLineAlign.ask(texts, only: LyricLineAlign.needsRomanizing)
            if !ask.lines.isEmpty {
                let reply = await ModuleRegistry.shared.romanizedLines(ask.lines, language: language)
                extra.romanized = LyricLineAlign.answer(reply, to: ask)
                    ?? LyricLineAlign.answer(ask.lines.map(latin), to: ask)
                    ?? extra.romanized
            }
        }
        return extra
    }

    private static func recognized(_ texts: [String]) -> String? {
        NLLanguageRecognizer.dominantLanguage(for: texts.joined(separator: "\n")).map(\.rawValue)
    }

    private static func latin(_ text: String) -> String {
        text.applyingTransform(.toLatin, reverse: false) ?? ""
    }

    private nonisolated static func onDevice(_ lines: [String], from: String?, to target: String) async -> [String]? {
        guard let from else { return nil }
        let source = Locale.Language(identifier: from), goal = Locale.Language(identifier: target)
        guard await LanguageAvailability().status(from: source, to: goal) == .installed else { return nil }
        let session = TranslationSession(installedSource: source, target: goal)
        let requests = lines.enumerated().map { TranslationSession.Request(sourceText: $0.element, clientIdentifier: String($0.offset)) }
        guard let responses = try? await session.translations(from: requests) else { return nil }
        var out = [String](repeating: "", count: lines.count)
        for response in responses {
            guard let id = response.clientIdentifier, let index = Int(id), out.indices.contains(index) else { continue }
            out[index] = response.targetText
        }
        return out
    }
}
