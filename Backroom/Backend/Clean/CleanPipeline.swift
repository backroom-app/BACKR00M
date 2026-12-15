import Combine
import Foundation

enum CleanFailure: Error {
    case noFile
    case unreadable
    case noModel
    case splitFailed(Error)
    case noListener(Error)
    case nothingHeard
    case stopped(Error)

    var message: String {
        switch self {
        case .noFile: "Couldn't get this song's audio. Download it and try again."
        case .unreadable: "Couldn't read this song's audio."
        case .noModel: "The vocal splitter isn't in this build."
        case .splitFailed(let error): "Couldn't split the vocals." + Self.code(error)
        case .noListener(let error): "Listening isn't available on this iPhone right now." + Self.code(error)
        case .nothingHeard: "Couldn't hear any words in this song."
        case .stopped(let error): "Cleaning stopped." + Self.code(error)
        }
    }

    private static func code(_ error: Error) -> String {
        #if DEBUG
        let made = error as NSError
        return " (\(made.domain) \(made.code))"
        #else
        ""
        #endif
    }
}

struct CleanCandidate: Sendable {
    let row: CleanMapRow
    let offset: Double
}

@MainActor
enum CleanPipeline {
    static let trustedAfter = 2

    static func titleKey(for track: MediaItem) -> String {
        track.title.tagFolded + "\n" + track.artistName.tagFolded
    }

    static func run(_ track: MediaItem, send: @escaping @MainActor (CleanEvent) -> Void) async throws -> CleanRecord {
        let source = try await sourceFile(for: track, send: send)
        let sharing = CreateService.shared.canShareCleanMaps
        send(.follow(sharing ? CleanStep.fromMap : CleanStep.full))
        send(.start(sharing ? .mapFound : .split))
        let audio: StereoAudio
        do {
            audio = try await off { try await CleanAudio.read(source) }
        } catch {
            throw CleanFailure.unreadable
        }
        let print = await Work.background { CleanPrint.make(audio) }
        let lengthMs = Int((audio.seconds * 1000).rounded())

        var candidate: CleanCandidate?
        var trusted: CleanCandidate?
        if sharing {
            let rows = (try? await CreateService.shared.findCleanMaps(isrc: track.isrc, titleKey: titleKey(for: track), lengthMs: lengthMs)) ?? []
            let matches = await Work.background { matching(rows, print: print) }
            candidate = matches.first
            trusted = matches.first { $0.row.confirmations >= trustedAfter && $0.row.listVersion >= WorkSafeWords.version }
        }

        if let trusted {
            send(.finish(.mapFound, words: nil))
            send(.start(.match))
            send(.finish(.match, words: nil))
        } else {
            send(.follow(CleanStep.full))
            send(.start(.split))
        }

        let vocals = try await split(audio, send: send)
        let voice = await Work.background { vocals.mono }

        var plan: CleanPlan?
        var agreed = candidate
        if let trusted {
            let fades = trusted.row.fades.map { $0.shifted(by: trusted.offset) }
            send(.start(.check))
            if let heard = try? await CleanListener.words(in: voice, around: fades),
               CleanPlanner.confirmed(fades, heard: heard) {
                plan = CleanPlan(fades: fades, wordCount: trusted.row.wordCount, unclear: [])
                send(.finish(.check, words: trusted.row.wordCount))
            } else {
                send(.follow([.listen, .find, .fade, .save]))
            }
        }

        if plan == nil {
            send(.start(.listen))
            let heard: [HeardWord]
            do {
                heard = try await CleanListener.words(in: voice)
            } catch {
                throw CleanFailure.noListener(error)
            }
            let lyrics = await timedLyrics(for: track)
            guard !heard.isEmpty || !lyrics.isEmpty else { throw CleanFailure.nothingHeard }
            send(.finish(.listen, words: nil))
            send(.start(.find))
            var found = await Work.background { CleanPlanner.plan(heard: heard, lyrics: lyrics, songLength: audio.seconds) }
            if let candidate {
                let theirs = candidate.row.fades.map { $0.shifted(by: candidate.offset) }
                let placed = heard + lyrics.flatMap(\.words)
                let joined = CleanPlanner.joined(found, theirs: theirs, theirWords: candidate.row.wordCount, heard: placed)
                found = joined.plan
                if !joined.agrees { agreed = nil }
            }
            plan = found
            send(.unclear(found.unclear))
            send(.finish(.find, words: found.wordCount))
        }
        guard let plan else { throw CleanFailure.nothingHeard }

        send(.start(.fade))
        let clean = await Work.background { CleanMixer.render(mix: audio, vocals: vocals, fades: plan.fades) }
        send(.finish(.fade, words: nil))

        send(.start(.save))
        let file = CleanLibrary.fileName(for: track.id)
        let url = CleanLibrary.folder.appendingPathComponent(file)
        try await off {
            try FileManager.default.createDirectory(at: CleanLibrary.folder, withIntermediateDirectories: true)
            try? FileManager.default.removeItem(at: url)
            try CleanAudio.writeAAC(clean, to: url)
        }
        let record = CleanRecord(file: file, fades: plan.fades, wordCount: plan.wordCount, unclear: plan.unclear,
                                 listVersion: WorkSafeWords.version, playClean: true, made: Date())
        var owners = Set(SongCopies.of(track.id)).union([track.id])
        if source != track.localFileURL { owners.formUnion(SongCopies.of(DatabaseStore.localID(source))) }
        for owner in owners { CleanLibrary.shared.store(record, for: owner) }
        send(.finish(.save, words: nil))

        if sharing, trusted == nil, !plan.fades.isEmpty {
            share(track, plan: plan, print: print, lengthMs: lengthMs, candidate: agreed)
        }
        return record
    }

    nonisolated static func matching(_ rows: [CleanMapRow], print: CleanPrint) -> [CleanCandidate] {
        rows.compactMap { row in
            guard let theirs = CleanPrint(encoded: row.print), CleanFadeCheck.valid(row.fades) else { return nil }
            let match = CleanPrintCompare.compare(print, theirs)
            return match.isSame ? CleanCandidate(row: row, offset: match.offset) : nil
        }
        .sorted { $0.row.confirmations > $1.row.confirmations }
    }

    private static func share(_ track: MediaItem, plan: CleanPlan, print: CleanPrint, lengthMs: Int, candidate: CleanCandidate?) {
        let key = titleKey(for: track)
        let encoded = print.encoded
        let sentLength = candidate?.row.lengthMs ?? lengthMs
        let sentPrint = candidate?.row.print ?? encoded
        let fades = CleanPlanner.shareable(plan.fades, offset: candidate?.offset ?? 0, lengthMs: sentLength)
        Task {
            try? await CreateService.shared.submitCleanMap(
                id: candidate?.row.id, isrc: track.isrc, titleKey: key, lengthMs: sentLength, print: sentPrint,
                fades: fades, wordCount: plan.wordCount, listVersion: WorkSafeWords.version)
        }
    }

    private static func sourceFile(for track: MediaItem, send: @escaping @MainActor (CleanEvent) -> Void) async throws -> URL {
        if let local = track.localFileURL, FileManager.default.fileExists(atPath: local.path) { return local }
        if let saved = AlbumDownloads.savedFile(for: track) { return saved }
        send(.prepend(.download))
        send(.start(.download))
        let manager = OfflineDownloadManager.shared
        let watch = manager.$jobs
            .compactMap { $0[track.id]?.progress }
            .removeDuplicates()
            .receive(on: RunLoop.main)
            .sink { value in MainActor.assumeIsolated { send(.progress(.download, value)) } }
        defer { watch.cancel() }
        guard let url = await AlbumDownloads.file(for: track) else { throw CleanFailure.noFile }
        send(.finish(.download, words: nil))
        return url
    }

    private static func split(_ audio: StereoAudio, send: @escaping @MainActor (CleanEvent) -> Void) async throws -> StereoAudio {
        do {
            return try await off {
                try await VocalSplitter.vocals(of: audio) { value in
                    Work.onMain { send(.progress(.split, value)) }
                }
            }
        } catch CleanAudioError.noModel {
            throw CleanFailure.noModel
        } catch {
            throw CleanFailure.splitFailed(error)
        }
    }

    private static func timedLyrics(for track: MediaItem) async -> [TimedLyricLine] {
        guard let lyrics = await LyricsService.lyrics(for: track), lyrics.isSynced else { return [] }
        let timed = lyrics.lines.compactMap { line -> (Double, LyricLine)? in
            line.time.map { ($0, line) }
        }
        return timed.enumerated().map { index, entry in
            let next = index + 1 < timed.count ? timed[index + 1].0 : nil
            return TimedLyricLine(
                text: entry.1.text, start: entry.0, end: next,
                words: entry.1.words.map { HeardWord(text: $0.text, start: $0.start, end: $0.end) })
        }
    }

    private static func off<T: Sendable>(_ body: @escaping @Sendable () async throws -> T) async throws -> T {
        let result: Result<T, Error> = await Work.background {
            do { return .success(try await body()) } catch { return .failure(error) }
        }
        return try result.get()
    }
}

enum CleanFadeCheck {
    static let longest = 30.0

    static func valid(_ fades: [CleanFade]) -> Bool {
        fades.count <= 2000 && fades.allSatisfy { $0.start >= 0 && $0.end > $0.start && $0.end - $0.start <= longest }
    }
}
