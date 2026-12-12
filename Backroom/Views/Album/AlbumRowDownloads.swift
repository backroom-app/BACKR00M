import Combine
import SwiftUI

@MainActor
enum AlbumRowDownload {
    static func statuses(_ songs: [Song]) -> [TrackDownloadStatus] {
        LibraryState.shared.shown(songs.compactMap(\.item)).map(\.download)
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
        let missing = statuses.filter { $0 == .notDownloaded || $0.isFailed }.count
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

@Observable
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

struct AlbumDockFlyer<Glyph: View>: View, Animatable {
    let from: CGPoint
    let to: CGPoint
    var progress: CGFloat
    let title: String?
    @ViewBuilder let glyph: () -> Glyph

    nonisolated var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    private var startSize: CGSize {
        title == nil
            ? CGSize(width: Design.Album.dockFlyerSide, height: Design.Album.dockFlyerSide)
            : CGSize(width: Design.Album.actionPillWidth, height: Design.Album.actionPillHeight)
    }

    private static func labelWidth(_ title: String) -> CGFloat {
        let font = UIFont.systemFont(ofSize: UIFont.preferredFont(forTextStyle: .body).pointSize, weight: .semibold)
        return (title as NSString).size(withAttributes: [.font: font]).width.rounded(.up)
    }

    private func label(_ share: CGFloat) -> some View {
        HStack(spacing: Design.Space.s * share) {
            glyph()
            if let title {
                Text(title)
                    .fixedSize()
                    .frame(width: Self.labelWidth(title) * share, alignment: .leading)
                    .opacity(share)
            }
        }
    }

    var body: some View {
        let size = AlbumDockPath.glass(from: startSize, to: CGSize(width: TopBarSize.glass, height: TopBarSize.glass),
                                       progress: progress)
        let share = AlbumDockPath.labelShare(progress)
        let white = title == nil ? 0 : share
        ZStack {
            label(share).foregroundStyle(.white).opacity(1 - white)
            label(share).foregroundStyle(.black).opacity(white)
        }
        .font(.body.weight(.semibold))
        .frame(width: size.width, height: size.height)
        .background(Color.white.opacity(white), in: Capsule())
        .clipShape(Capsule())
        .glassEffect(.clear, in: Capsule())
        .position(AlbumDockPath.point(from: from, to: to, progress: progress))
    }
}

struct AlbumDockFlight<Glyph: View>: View {
    let homeRow: DockHomeRow
    let slots: [Int]
    let dockFrames: [Int: CGRect]
    let target: CGFloat
    let pillTitle: String?
    let home: (Int, CGRect) -> CGPoint
    let onSettled: (CGFloat) -> Void
    @ViewBuilder let glyph: (Int) -> Glyph
    @State private var progress: CGFloat

    init(homeRow: DockHomeRow, slots: [Int], dockFrames: [Int: CGRect], target: CGFloat, pillTitle: String?,
         home: @escaping (Int, CGRect) -> CGPoint, onSettled: @escaping (CGFloat) -> Void,
         @ViewBuilder glyph: @escaping (Int) -> Glyph) {
        self.homeRow = homeRow
        self.slots = slots
        self.dockFrames = dockFrames
        self.target = target
        self.pillTitle = pillTitle
        self.home = home
        self.onSettled = onSettled
        self.glyph = glyph
        _progress = State(initialValue: 1 - target)
    }

    var body: some View {
        let row = homeRow.rect
        GeometryReader { proxy in
            let origin = proxy.frame(in: .global).origin
            ForEach(slots, id: \.self) { slot in
                let frame = dockFrames[slot] ?? .zero
                let from = AlbumDockPath.start(home(slot, row), dock: frame)
                AlbumDockFlyer(from: CGPoint(x: from.x - origin.x, y: from.y - origin.y),
                               to: CGPoint(x: frame.midX - origin.x, y: frame.midY - origin.y),
                               progress: progress,
                               title: slot == 1 ? pillTitle : nil) { glyph(slot) }
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .onAppear { fly(to: target) }
        .onChange(of: target) { _, end in fly(to: end) }
    }

    private func fly(to end: CGFloat) {
        withAnimation(.spring(duration: 0.5, bounce: 0.2), completionCriteria: .removed) {
            progress = end
        } completion: {
            onSettled(end)
        }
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
    let shown: SongShown?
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
                RowFavoriteMark(shown: shown)
                if tracked, let item = song.item {
                    RowDownloadLive(item: item)
                } else if let shown {
                    RowDownloadMark(status: shown.download)
                }
            }
        }
    }
}

private struct RowFavoriteMark: View {
    let shown: SongShown?

    var body: some View {
        if shown?.isFavorite == true {
            Image(icon: FavoriteSymbol.state(true))
                .resizable()
                .scaledToFit()
                .frame(width: Design.Album.downloadedDisc, height: Design.Album.downloadedDisc)
                .seeThrough(Palette.trackNumber)
                .accessibilityLabel("Favorite")
        }
    }
}

struct RowDownloadMark: View {
    let status: TrackDownloadStatus

    static func draws(_ status: TrackDownloadStatus) -> Bool {
        switch status {
        case .offline, .downloading: true
        case .notDownloaded, .failed, .skipped: false
        }
    }

    var body: some View {
        switch status {
        case .offline: DownloadedTrackDisc()
        case .downloading(let progress): RowDownloadRing(progress: progress)
        case .notDownloaded, .failed, .skipped: EmptyView()
        }
    }
}

private struct RowDownloadLive: View {
    @ObservedObject private var downloads = OfflineDownloadManager.shared
    let item: MediaItem

    var body: some View {
        RowDownloadMark(status: LibraryState.shared.shown(item).download)
    }
}
