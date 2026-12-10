import Combine
import SwiftUI

@MainActor
enum AlbumRowDownload {
    static func status(_ song: Song) -> TrackDownloadStatus {
        AlbumDownloads.status(id: song.sourceID, isLocal: song.isOffline, skipped: song.pending)
    }

    static func statuses(_ songs: [Song]) -> [TrackDownloadStatus] {
        songs.map(status)
    }
}

@MainActor
final class DownloadAccessoryIDs: ObservableObject {
    @Published private(set) var ids: Set<String> = []
    private var subscription: AnyCancellable?

    init() {
        #if DEBUG
        let started = CFAbsoluteTimeGetCurrent()
        defer {
            TouchLog.log(String(format: "album build accessory ids %.2f", (CFAbsoluteTimeGetCurrent() - started) * 1000))
        }
        #endif
        let manager = OfflineDownloadManager.shared
        let saved = Set(OfflineDownloadManager.loadRemap().keys)
        ids = saved.union(Self.ids(manager.jobs))
        subscription = manager.$jobs
            .map { saved.union(Self.ids($0)) }
            .removeDuplicates()
            .sink { [weak self] in self?.ids = $0 }
    }

    private static func ids(_ jobs: [String: OfflineDownloadManager.JobProgress]) -> Set<String> {
        Set(jobs.filter { $0.value.error == nil }.keys)
    }
}

struct AlbumDownloadHost: View {
    #if DEBUG
    private static func trace(phase: AlbumDownloadPhase?, shown: AlbumDownloadPhase, statuses: [TrackDownloadStatus], songs: [Song]) -> String {
        let offline = statuses.filter { $0 == .offline }.count
        let running = statuses.filter(\.isDownloading).count
        let missing = statuses.filter { $0 == .notDownloaded }.count
        let jobs = OfflineDownloadManager.shared.jobs
        let matched = songs.compactMap(\.sourceID).filter { jobs[$0] != nil }.count
        return "album download started=\(phase.map { "\($0)" } ?? "nil") shown=\(shown) offline=\(offline) running=\(running) missing=\(missing) songs=\(songs.count) jobs=\(jobs.count) matched=\(matched) first=\(songs.first?.sourceID ?? "nil")"
    }
    #endif

    @ObservedObject private var downloads = OfflineDownloadManager.shared
    let songs: [Song]
    let phase: AlbumDownloadPhase?
    let onSettled: () -> Void
    let action: (AlbumDownloadPhase) -> Void

    var body: some View {
        let statuses = AlbumRowDownload.statuses(songs)
        let shown = AlbumDownloadSummary.shown(started: phase, statuses)
        AlbumDownloadControl(phase: shown, fraction: AlbumDownloadSummary.fraction(statuses)) {
            action(shown)
        }
        .onChange(of: AlbumDownloadSummary.phase(statuses)) { old, new in
            if AlbumDownloadSummary.started(phase, from: old, to: new) == nil, phase != nil { onSettled() }
        }
        #if DEBUG
        .task(id: Self.trace(phase: phase, shown: shown, statuses: statuses, songs: songs)) {
            TouchLog.log(Self.trace(phase: phase, shown: shown, statuses: statuses, songs: songs))
        }
        #endif
    }
}

struct DockedDownloadButton: View {
    @ObservedObject private var downloads = OfflineDownloadManager.shared
    let songs: [Song]
    let phase: AlbumDownloadPhase?
    let onSettled: () -> Void
    let action: (AlbumDownloadPhase) -> Void

    var body: some View {
        let statuses = AlbumRowDownload.statuses(songs)
        let shown = AlbumDownloadSummary.shown(started: phase, statuses)
        TopBarButton(systemName: Self.symbol(shown), label: "Download") { action(shown) }
            .onChange(of: AlbumDownloadSummary.phase(statuses)) { old, new in
                if AlbumDownloadSummary.started(phase, from: old, to: new) == nil, phase != nil { onSettled() }
            }
    }

    static func symbol(_ phase: AlbumDownloadPhase) -> String {
        switch phase {
        case .idle: DownloadMenuSymbol.name
        case .estimating, .downloading: "stop.circle"
        case .downloaded: "checkmark"
        }
    }
}

struct DockedDownloadGlyph: View {
    @ObservedObject private var downloads = OfflineDownloadManager.shared
    let songs: [Song]
    let phase: AlbumDownloadPhase?

    var body: some View {
        let shown = AlbumDownloadSummary.shown(started: phase, AlbumRowDownload.statuses(songs))
        Image(icon: DockedDownloadButton.symbol(shown))
    }
}

final class DockHomeRow {
    var rect: CGRect = .zero
}

extension View {
    @ViewBuilder
    func hiddenWhile(_ condition: Bool) -> some View {
        if condition { hidden() } else { self }
    }

    func hiddenUntil(_ shown: Bool) -> some View {
        hiddenWhile(!shown)
    }
}

struct AlbumDockFlyer<Glyph: View>: View {
    let from: CGPoint
    let to: CGPoint
    let progress: CGFloat
    let emerges: Bool
    @ViewBuilder let glyph: () -> Glyph

    var body: some View {
        let grow = emerges ? 0.4 + 0.6 * progress : 1
        glyph()
            .font(.body.weight(.semibold))
            .foregroundStyle(.white)
            .frame(width: Design.Album.dockFlyerSide, height: Design.Album.dockFlyerSide)
            .background(Circle().fill(Palette.controlBackground).opacity(emerges ? 0 : 1 - progress))
            .scaleEffect((1 - 0.375 * progress) * grow)
            .opacity(emerges ? progress : 1)
            .position(x: from.x + (to.x - from.x) * progress,
                      y: from.y + (to.y - from.y) * progress)
    }
}

struct LazyMenuItems<Content: View>: View {
    let build: () -> Content

    init(@ViewBuilder build: @escaping () -> Content) {
        self.build = build
    }

    var body: some View {
        build()
    }
}

struct RowDownloadAccessory: View {
    let song: Song
    let tracked: Bool

    var body: some View {
        if !song.pending {
            HStack(spacing: Design.Space.s) {
                if song.coverInRow, let length = SongLength.text(TimeInterval(song.durationSeconds)) {
                    Text(length)
                        .font(.system(size: Design.TextSize.footnote))
                        .monospacedDigit()
                        .seeThrough(Palette.trackNumber)
                }
                if song.isOffline {
                    DownloadedTrackDisc()
                } else if tracked {
                    RowDownloadLive(song: song)
                }
            }
        }
    }
}

private struct RowDownloadLive: View {
    @ObservedObject private var downloads = OfflineDownloadManager.shared
    let song: Song

    var body: some View {
        if !song.pending {
            switch AlbumRowDownload.status(song) {
            case .offline: DownloadedTrackDisc()
            case .downloading(let progress): RowDownloadRing(progress: progress)
            case .notDownloaded, .skipped: EmptyView()
            }
        }
    }
}
