import Foundation

enum AlbumDownloadPhase: Equatable {
    case idle
    case estimating
    case downloading
    case downloaded
}

enum TrackDownloadStatus: Equatable {
    case offline
    case downloading(Double)
    case notDownloaded
    case failed(String)
    case skipped

    var isDownloading: Bool { if case .downloading = self { true } else { false } }
    var isFailed: Bool { if case .failed = self { true } else { false } }

    static func make(isOffline: Bool, job: DownloadJobSnapshot?, skipped: Bool = false) -> TrackDownloadStatus {
        if skipped { return .skipped }
        if isOffline { return .offline }
        guard let job else { return .notDownloaded }
        if let failure = job.failure { return .failed(failure.words) }
        if job.isCompleted { return .notDownloaded }
        return .downloading(job.progress)
    }

    static func of(id: String?, isLocal: Bool, skipped: Bool = false,
                   job: (String) -> DownloadJobSnapshot?, saved: (String) -> Bool) -> TrackDownloadStatus {
        make(isOffline: isLocal || (id.map(saved) ?? false), job: id.flatMap(job), skipped: skipped)
    }

    static func of(item: MediaItem, job: (String) -> DownloadJobSnapshot?, saved: (String) -> Bool) -> TrackDownloadStatus {
        if case .createTrack = item.source { return .skipped }
        return make(isOffline: !item.source.isStream || item.remoteIDs.contains(where: saved), job: job(item.id),
             skipped: DownloadPlan.isPreviewOnly(item))
    }
}

enum AlbumDownloadTap: Equatable {
    case start
    case cancel
    case confirmRemove
}

enum AlbumDownloadSummary {
    static func tap(_ phase: AlbumDownloadPhase) -> AlbumDownloadTap {
        switch phase {
        case .idle: .start
        case .estimating, .downloading: .cancel
        case .downloaded: .confirmRemove
        }
    }

    private static func counted(_ statuses: [TrackDownloadStatus]) -> [TrackDownloadStatus] {
        statuses.filter { $0 != .skipped }
    }

    static func phase(_ statuses: [TrackDownloadStatus]) -> AlbumDownloadPhase {
        let counted = Self.counted(statuses)
        if counted.contains(where: \.isDownloading) { return .downloading }
        if !counted.isEmpty, counted.allSatisfy({ $0 == .offline }) { return .downloaded }
        return .idle
    }

    static func shown(started: AlbumDownloadPhase?, _ statuses: [TrackDownloadStatus]) -> AlbumDownloadPhase {
        let real = phase(statuses)
        guard let started else { return real }
        if started == .downloading, real == .downloaded { return .downloaded }
        return started
    }

    static func started(_ started: AlbumDownloadPhase?, from old: AlbumDownloadPhase, to new: AlbumDownloadPhase) -> AlbumDownloadPhase? {
        old == .downloading && new != .downloading ? nil : started
    }

    static func failure(_ statuses: [TrackDownloadStatus]) -> String? {
        for status in statuses { if case .failed(let reason) = status { return reason } }
        return nil
    }

    static func fraction(_ statuses: [TrackDownloadStatus]) -> Double {
        let counted = Self.counted(statuses)
        guard !counted.isEmpty else { return 1 }
        var total = 0.0
        for status in counted {
            switch status {
            case .offline: total += 1
            case .downloading(let progress): total += max(0.02, progress)
            case .notDownloaded, .failed, .skipped: break
            }
        }
        return min(1, total / Double(counted.count))
    }
}


struct AlbumDownloadAnswer: Equatable {
    let started: AlbumDownloadPhase?
    let phase: AlbumDownloadPhase
    let shown: AlbumDownloadPhase
    let fraction: Double

    init(started: AlbumDownloadPhase?, _ statuses: [TrackDownloadStatus]) {
        self.started = started
        phase = AlbumDownloadSummary.phase(statuses)
        shown = AlbumDownloadSummary.shown(started: started, statuses)
        fraction = AlbumDownloadSummary.fraction(statuses)
    }

    var tap: AlbumDownloadTap { AlbumDownloadSummary.tap(shown) }

    static func settles(_ started: AlbumDownloadPhase?, from old: AlbumDownloadPhase, to new: AlbumDownloadPhase) -> Bool {
        started != nil && AlbumDownloadSummary.started(started, from: old, to: new) == nil
    }
}

enum DownloadedVideos {
    static func localIDs(remap: [String: String], isVideo: (String) -> Bool, localID: (String) -> String) -> Set<String> {
        Set(remap.compactMap { streamID, path in isVideo(streamID) ? localID(path) : nil })
    }

    static func countsAsDuplicate(isVideo: Bool) -> Bool { !isVideo }
}
