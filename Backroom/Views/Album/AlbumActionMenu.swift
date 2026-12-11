import SwiftUI

enum DownloadMenuSymbol {
    static let name = "arrow.down"
}

// MARK: - Header download control

/// The album header's third circle: arrow -> spinning ring -> ring + square
/// -> checkmark. Every state keeps the traced 48pt circle and #454545 fill
/// so the row never moves between states (the reference's own button is the
/// same circle before, during and after a download).
struct AlbumDownloadControl: View {
    let phase: AlbumDownloadPhase
    /// Live aggregate progress (0...1) while downloading.
    let fraction: Double
    let action: () -> Void

    /// The reference arc never starts below a quarter of the circle: the first
    /// real byte of progress would otherwise draw a hairline.
    private var arc: CGFloat {
        switch phase {
        case .idle: return 0
        case .estimating: return 0.25
        case .downloading: return CGFloat(max(0.25, min(1, fraction)))
        case .downloaded: return 1
        }
    }

    var body: some View {
        Button(action: action) {
            ZStack {
                switch phase {
                case .idle:
                    Image(icon: DownloadMenuSymbol.name)
                        // Same 19pt semibold glyph the circle carried before
                        // (traced against the reference's own arrow).
                        .font(.system(size: Design.Album.actionCircleGlyph, weight: .semibold))
                        .foregroundStyle(.white)
                case .estimating, .downloading:
                    ring
                    // 9.3pt square, the reference's own centre mark.
                    RoundedRectangle(cornerRadius: Design.Album.downloadControlMarkCorner, style: .continuous)
                        .fill(.white)
                        .frame(width: Design.Album.downloadControlMark, height: Design.Album.downloadControlMark)
                        .opacity(phase == .estimating ? 0 : 1)
                        .scaleEffect(phase == .estimating ? 0.4 : 1)
                        .animation(.easeOut(duration: 0.18).delay(0.12), value: phase)
                case .downloaded:
                    // The real SF Symbol, revealed along its own stroke. The
                    // symbol's `.drawOn` effect left the glyph undrawn here
                    // (a completed download showed an empty circle), so the
                    // draw-on is a widening reveal of the same system glyph.
                    Image(icon: "checkmark")
                        .font(.system(size: Design.Album.actionCircleGlyph, weight: .semibold))
                        .foregroundStyle(.white)
                        .mask(alignment: .leading) {
                            GeometryReader { geo in
                                Rectangle()
                                    .frame(width: geo.size.width * checkProgress)
                            }
                        }
                }
            }
            .frame(width: Design.Album.actionCircle, height: Design.Album.actionCircle)
            .actionGlass(in: Circle())
        }
        .buttonStyle(.plain)
        .onChange(of: phase) { _, new in
            if new == .downloaded {
                checkProgress = 0
                withAnimation(.easeOut(duration: 0.34)) { checkProgress = 1 }
            } else {
                checkProgress = 0
            }
        }
        .onAppear {
            if phase == .downloaded { checkProgress = 1 }
        }
    }

    /// Draw-on progress of the completed tick (0...1).
    @State private var checkProgress: CGFloat = 0

    private var ring: some View {
        ZStack {
            // Background track: the full outline, dimmed.
            Circle()
                .stroke(Color.white.opacity(0.30), lineWidth: 2)
            // Progress: trimmed from the top, clockwise.
            if phase == .estimating {
                TimelineView(.animation(minimumInterval: 1 / 60)) { context in
                    progressArc
                        .rotationEffect(.degrees(spin(at: context.date)))
                }
            } else {
                progressArc
                    .animation(.easeInOut(duration: 0.3), value: arc)
            }
        }
        // The 2026-10-28 still measures the real ring at 28.00 outside with
        // 2.00 of ink (x 897-980, y 1464-1547 px at @3x), so the PATH is
        // 26.00 and the 2pt stroke straddles it. The track reads 125 grey over
        // the #454545 fill: white at 0.30 (69 + 0.30 x 186).
        .frame(width: Design.Album.downloadControlRing, height: Design.Album.downloadControlRing)
    }

    /// Quarter circle at 12 o'clock, growing clockwise with real progress.
    private var progressArc: some View {
        Circle()
            .trim(from: 0, to: arc)
            .stroke(.white, style: StrokeStyle(lineWidth: 2, lineCap: .round))
            .rotationEffect(.degrees(-90))
    }

    /// One turn every 1.1s while estimating (the App Store spinner's rate);
    /// zero once the real progress takes over, which is also what snaps the
    /// arc back to start at the top.
    private func spin(at date: Date) -> Double {
        guard phase == .estimating else { return 0 }
        let period = 1.1
        return (date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: period) / period) * 360
    }
}

// MARK: - Per-row download ring

/// The reference app's per-song ring while an album is downloading: a 2pt outline, 12.67pt
/// across (x 965-1002 px at @3x), grey with the white arc filling clockwise
/// from the top — the same ring as the header's button at row scale. The row
/// keeps a 32pt tap/space cell so the title never moves when the ring becomes
/// the reference app's offline disc once the file lands.
struct RowDownloadRing: View {
    /// 0...1 for this track's job.
    let progress: Double

    var body: some View {
        DownloadRing(progress: progress, diameter: 12.67)
        // Same slot as the downloaded disc (12.5 wide): the old 32pt cell centred the
        // ring ~10pt left of where the disc lands (owner).
        .frame(width: Design.Album.downloadedDisc, height: Design.Control.small)
        .accessibilityLabel("Downloading for offline")
    }
}

struct DownloadRing: View {
    let progress: Double
    let diameter: CGFloat

    var body: some View {
        ZStack {
            Circle()
                .stroke(.white.opacity(0.34), lineWidth: 2)
            Circle()
                .trim(from: 0, to: CGFloat(min(max(progress, 0.02), 1)))
                .stroke(.white, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
        .frame(width: diameter, height: diameter)
    }
}

// MARK: - Downloaded row indicator

/// The reference app's per-row "this track is offline" mark: a filled disc with the
/// down arrow KNOCKED OUT of it (the glyph is a hole showing the row behind,
/// not a dark letter), 12.5pt across, sitting left of the row's dots.
struct DownloadedTrackDisc: View {
    var body: some View {
        Circle()
            .fill(Palette.trackNumber)
            .frame(width: Design.Album.downloadedDisc, height: Design.Album.downloadedDisc)
            .overlay {
                Image(icon: DownloadMenuSymbol.name)
                    .font(.system(size: Design.Album.downloadedDiscGlyph, weight: .bold))
                    .foregroundStyle(.black)
                    .blendMode(.destinationOut)
                    // The glyph's ink sat 1px left and 0.5px low of the disc's centre (measured @3x).
                    .offset(x: 1.0 / 3, y: -0.5 / 3)
            }
            .compositingGroup()
            .blendMode(.plusLighter)
    }
}

// MARK: - Downloaded copies (a URL download, never the owner's own files)

/// One place that answers "is this album's audio a download?" and that
/// deletes those copies again. A downloaded album is addressed from two
/// sides: the streaming row (its remote id is a key in the remote->local
/// index) and the local file the scan turned that download into (id
/// `local.<path>`). Both must resolve, or "Delete download" leaves the file
/// behind and the album never goes back to streaming. The index is also what
/// keeps the owner's OWN imports safe: a path that is not a value in it was
/// never written by the downloader, so it is never deleted.
@MainActor
enum AlbumOfflineCopies {
    /// Paths of the files the downloader wrote for these ids, in order and
    /// without repeats.
    static func downloadedPaths(forIDs ids: [String]) -> [String] {
        var paths: [String] = []
        for id in ids {
            var path: String?
            if id.hasPrefix("local.") {
                let local = String(id.dropFirst("local.".count))
                if OfflineDownloadManager.isDownloadedCopy(localPath: local) { path = local }
            }
            if path == nil, let url = OfflineDownloadManager.localURL(forRemoteID: id) {
                path = url.path
            }
            guard let path, !path.isEmpty, !paths.contains(path) else { continue }
            paths.append(path)
        }
        return paths
    }

    /// True when any of these rows already has a downloaded file behind it —
    /// the album came from a URL, so its menu offers "Delete download"
    /// instead of "Download Offline".
    static func hasDownloads(_ ids: [String]) -> Bool {
        !downloadedPaths(forIDs: ids).isEmpty
    }

    /// Delete the copies and forget their index entries so every row streams
    /// again. The stream rows retired when these files landed are the album's
    /// only other record of itself, so they come back too (resolved BEFORE the
    /// index entries are dropped) — otherwise deleting a download empties the
    /// album out of the Library.
    static func remove(_ ids: [String]) async {
        let paths = downloadedPaths(forIDs: ids)
        var restoreIDs = ids
        for path in paths {
            restoreIDs.append(contentsOf: OfflineDownloadManager.remoteIDs(forLocalPath: path))
        }
        var removedPaths: [String] = []
        var emptiedFolders: [LibraryScanner.EmptiedFolder] = []
        for path in paths {
            // Never touch anything outside the app's own Documents tree.
            guard path.contains("/Documents/") else { continue }
            // Archive, not delete: older builds recorded fuzzy matches against
            // the owner's OWN imports in the download index, and those entries
            // can't be told apart now. Archive keeps any such file restorable
            // (Settings > Archived Songs), where it can also be deleted for good.
            guard let archived = try? LibraryScanner.archiveFile(at: URL(fileURLWithPath: path)) else { continue }
            removedPaths.append(path)
            emptiedFolders += [archived.emptiedFolder].compactMap { $0 }
            OfflineDownloadManager.forgetDownload(localPath: path)
        }
        EmptiedFolderPrompt.shared.offer(emptiedFolders)
        for id in ids { OfflineDownloadManager.forgetDownload(remoteID: id) }
        // The user chose streaming for these: Auto Download must not re-fetch them.
        AutoLibraryDownloader.optOut(ids: restoreIDs)
        let retired = OfflineDownloadManager.takeRetiredStreamRows(matching: restoreIDs)
        if !retired.isEmpty { DatabaseStore.addToLibrary(retired) }
        guard !removedPaths.isEmpty else { return }
        await MediaLibrary.shared.refresh(forceScan: true)
    }

    static func deleteAlbum(_ album: LocalAlbum, files: [MediaItem]) -> Bool {
        var ids = album.tracks.map(\.id)
        for item in files {
            if let path = item.localFileURL?.path {
                ids.append(contentsOf: OfflineDownloadManager.remoteIDs(forLocalPath: path))
            }
        }
        let archived = LibraryScanner.archiveAlbum(tracks: files)
        EmptiedFolderPrompt.shared.offer(archived.emptiedFolders)
        guard !archived.moved.isEmpty else { return false }
        for id in ids { OfflineDownloadManager.forgetDownload(remoteID: id) }
        for item in archived.moved {
            if let path = item.localFileURL?.path {
                OfflineDownloadManager.forgetDownload(localPath: path)
            }
        }
        _ = OfflineDownloadManager.takeRetiredStreamRows(matching: ids)
        DatabaseStore.deleteFromDatabase(itemIDs: Set(album.tracks.map(\.id)))
        return true
    }
}

@MainActor
final class EmptiedFolderPrompt: ObservableObject {
    static let shared = EmptiedFolderPrompt()

    @Published private(set) var pending: [LibraryScanner.EmptiedFolder] = []

    func offer(_ folders: [LibraryScanner.EmptiedFolder]) {
        pending += folders
    }

    func offer(_ folder: LibraryScanner.EmptiedFolder?) {
        offer(folder.map { [$0] } ?? [])
    }

    func resolveFirst() {
        if !pending.isEmpty { pending.removeFirst() }
    }
}

extension View {
    func emptiedFolderAlert() -> some View {
        modifier(EmptiedFolderAlert())
    }
}

private struct EmptiedFolderAlert: ViewModifier {
    @ObservedObject private var prompt = EmptiedFolderPrompt.shared

    func body(content: Content) -> some View {
        content.alert(
            prompt.pending.first.map { "Would you like to delete the empty folder “\($0.name)”?" } ?? "",
            isPresented: Binding(
                get: { !prompt.pending.isEmpty },
                set: { if !$0 { prompt.resolveFirst() } }),
            presenting: prompt.pending.first
        ) { folder in
            Button("Delete Folder", role: .destructive) {
                LibraryScanner.removeEmptiedFolder(folder)
            }
            Button("Keep", role: .cancel) {}
        } message: { folder in
            Text(folder.message)
        }
    }
}

// MARK: - shared library-album menu + delete

/// "Delete from Library" row. The icon is a pre-tinted UIImage because menus
/// (and the monochrome menu tint) recolour any template symbol, so a SwiftUI
/// foregroundStyle only reddens the text.
struct DeleteFromLibraryLabel: View {
    var body: some View {
        Label {
            Text("Delete from Library").foregroundStyle(.red)
        } icon: {
            // Resolved for dark: the app is dark-only, and the light systemRed
            // (255,59,48) is a different red from the text's (255,69,58).
            Image(menuIcon: "trash",
                  color: UIColor.systemRed.resolvedColor(with: UITraitCollection(userInterfaceStyle: .dark)))
        }
    }
}

/// The one long-press menu for a library album, shared by Recently Added and
/// the Albums grid.
struct LocalAlbumMenu: View {
    let album: LocalAlbum
    let onAddToPlaylist: ([MediaItem]) -> Void
    let onDelete: (LocalAlbum) -> Void
    var managesPins = false
    // Not observed: the menu is built on long-press, and player ticks
    // must not re-render the grids that host it.
    private let player = MusicBackend.shared.player

    private func start(shuffled: Bool) {
        StartPlayback.album(album.tracks, shuffled: shuffled)
    }

    var body: some View {
        Group {
            Button { start(shuffled: false) } label: { Label("Play", icon: "play.fill") }
            Button { player.playNext(SongVideoChoice.shared.queue(album.tracks).items) } label: {
                Label("Play Next", icon: "text.line.first.and.arrowtriangle.forward")
            }
            Button { start(shuffled: true) } label: { Label("Shuffle", icon: "shuffle") }
            Divider()
            PinMenuItem(pin: LibraryPin(kind: .album, key: album.id), spot: .pin)
            Button { onAddToPlaylist(album.tracks) } label: {
                Label("Add to Playlist…", icon: "text.badge.plus")
            }
            // An album that came from a URL already has its files: the same
            // entry deletes those copies and puts the album back to
            // streaming, instead of downloading what is already on disk.
            let downloadIDs = album.tracks.map(\.id)
            if album.sourceState() == .streamed {
                if AlbumOfflineCopies.hasDownloads(downloadIDs) {
                    Button {
                        Task { await AlbumOfflineCopies.remove(downloadIDs) }
                    } label: {
                        Label("Delete download", icon: DownloadMenuSymbol.name)
                    }
                } else {
                    Button {
                        let tracks = album.tracks, title = album.title
                        Task { await OfflineDownloadManager.shared.downloadBatch(tracks, label: title) }
                    } label: {
                        Label("Download Offline", icon: DownloadMenuSymbol.name)
                    }
                }
            }
            Button {
                // No vendor link exists for a local album — share a text card
                // with the FULL numbered tracklist in canonical play order.
                ShareKit.present([ShareText.album(album.title, album.artistName,
                                                  trackTitles: AlbumPresentation.canonicalOrder(album.tracks).map(\.title))])
            } label: {
                Label("Share Album", icon: "square.and.arrow.up")
            }
            Divider()
            Button(role: .destructive) { onDelete(album) } label: { DeleteFromLibraryLabel() }
            PinMenuItem(pin: LibraryPin(kind: .album, key: album.id), spot: .unpin)
            if managesPins { PinManageMenuItems(pin: LibraryPin(kind: .album, key: album.id)) }
        }
    }
}

struct OnlineAlbumMenu: View {
    let album: OnlineAlbum
    private let player = MusicBackend.shared.player

    var body: some View {
        Group {
            Button { withTracks { StartPlayback.album($0, shuffled: false) } } label: { Label("Play", icon: "play.fill") }
            Button { withTracks { player.playNext(SongVideoChoice.shared.queue($0).items) } } label: {
                Label("Play Next", icon: "text.line.first.and.arrowtriangle.forward")
            }
            Button { withTracks { StartPlayback.album($0, shuffled: true) } } label: { Label("Shuffle", icon: "shuffle") }
            Divider()
            Button { withTracks { DatabaseStore.addToLibrary($0) } } label: { Label("Add to Library", icon: "plus.square") }
            Button { withTracks { AddToPlaylist.present($0) } } label: { Label("Add to Playlist…", icon: "text.badge.plus") }
            Button {
                let title = album.title
                withTracks { tracks in Task { await OfflineDownloadManager.shared.downloadBatch(tracks, label: title) } }
            } label: {
                Label("Download Offline", icon: DownloadMenuSymbol.name)
            }
            Button { ShareKit.present([ShareText.card(album.title, album.artistName)]) } label: {
                Label("Share Album", icon: "square.and.arrow.up")
            }
        }
    }

    private func withTracks(_ use: @escaping @MainActor ([MediaItem]) -> Void) {
        let album = album
        Task { @MainActor in
            guard let tracks = try? await SearchService.shared.tracks(for: album), !tracks.isEmpty else { return }
            use(AlbumPresentation.canonicalOrder(tracks))
        }
    }
}

extension View {
    func albumHoldMenu(_ album: OnlineAlbum) -> some View {
        contextMenu { OnlineAlbumMenu(album: album) }
            .plainMenuTint()
    }

    func albumHoldMenu(_ item: ShelfItem, deleting: Binding<LocalAlbum?>) -> some View {
        modifier(ShelfItemHoldMenu(item: item, deleting: deleting))
    }

    func albumHoldMenu(_ album: LocalAlbum, deleting: Binding<LocalAlbum?>) -> some View {
        contextMenu {
            LocalAlbumMenu(album: album,
                           onAddToPlaylist: { AddToPlaylist.present($0) },
                           onDelete: { deleting.wrappedValue = $0 })
        }
        .plainMenuTint()
    }
}

private struct ShelfItemHoldMenu: ViewModifier {
    let item: ShelfItem
    @Binding var deleting: LocalAlbum?

    @ViewBuilder
    func body(content: Content) -> some View {
        switch item {
        case .album(let album): content.albumHoldMenu(album)
        case .library(let album): content.albumHoldMenu(album, deleting: $deleting)
        case .playlist: content
        }
    }
}

extension View {
    /// Confirm + perform "Delete from Library" for `pending`: file-backed
    /// albums move their files to Archive (never trashed); saved-from-search
    /// albums just drop their rows.
    func albumDeleteAlerts(_ pending: Binding<LocalAlbum?>,
                           onRemoved: @escaping () -> Void = {}) -> some View {
        modifier(AlbumDeleteAlerts(pending: pending, onRemoved: onRemoved))
    }
}

private struct AlbumDeleteAlerts: ViewModifier {
    @Binding var pending: LocalAlbum?
    let onRemoved: () -> Void
    @State private var nothingFound = false

    func body(content: Content) -> some View {
        content
            .alert("Are you sure?",
                   isPresented: Binding(get: { pending != nil },
                                        set: { if !$0 { pending = nil } }),
                   presenting: pending) { album in
                Button("Delete from Library", role: .destructive) { delete(album) }
                Button("Cancel", role: .cancel) {}
            } message: { album in
                if LibraryScanner.albumHasLocalFiles(album.tracks) {
                    Text("Removes “\(album.title)” from your library. Its audio files move to Archive and stay there until the archive is cleared.")
                } else {
                    Text("Removes “\(album.title)” and its \(album.tracks.count) saved song(s) from your library. No files are deleted.")
                }
            }
            .alert("Nothing to delete", isPresented: $nothingFound) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("No audio files for this album are on this device — there is nothing to move to Archive.")
            }
    }

    private func delete(_ album: LocalAlbum) {
        if LibraryScanner.albumHasLocalFiles(album.tracks) {
            guard AlbumOfflineCopies.deleteAlbum(album, files: album.tracks) else { nothingFound = true; return }
        } else {
            DatabaseStore.deleteFromDatabase(itemIDs: Set(album.tracks.map(\.id)))
        }
        Task { await MediaLibrary.shared.refresh(forceScan: true) }
        onRemoved()
    }
}
