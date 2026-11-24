import SwiftUI

enum DownloadMenuSymbol {
    static let name = "arrow.down"
}

// MARK: - Album download phase

/// The header download circle's four states, traced from the 2026-10-28
/// screen recording (00:01:23 ring, 00:01:53 ring + square, 00:44:24 full
/// ring, 00:46:30 checkmark):
///   idle        — the plain down arrow (before anything is downloaded)
///   estimating  — a 25% arc spinning while the app works out how long the
///                 download will take (the App Store's own download spinner)
///   downloading — ring + the rounded square, arc bound to real progress
///                 (never below 25%, where it always starts)
///   downloaded  — ring and square gone, checkmark drawn on left to right
enum AlbumDownloadPhase: Equatable {
    case idle
    case estimating
    case downloading
    case downloaded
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

    /// Apple's arc never starts below a quarter of the circle: the first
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
                    Image(systemName: DownloadMenuSymbol.name)
                        // Same 19pt semibold glyph the circle carried before
                        // (traced against the reference's own arrow).
                        .font(.system(size: 19, weight: .semibold))
                        .foregroundStyle(.white)
                case .estimating, .downloading:
                    ring
                    // 9.3pt square, the reference's own centre mark.
                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                        .fill(.white)
                        .frame(width: 9.3, height: 9.3)
                        .opacity(phase == .estimating ? 0 : 1)
                        .scaleEffect(phase == .estimating ? 0.4 : 1)
                        .animation(.easeOut(duration: 0.18).delay(0.12), value: phase)
                case .downloaded:
                    // The real SF Symbol, revealed along its own stroke. The
                    // symbol's `.drawOn` effect left the glyph undrawn here
                    // (a completed download showed an empty circle), so the
                    // draw-on is a widening reveal of the same system glyph.
                    Image(systemName: "checkmark")
                        .font(.system(size: 19, weight: .semibold))
                        .foregroundStyle(.white)
                        .mask(alignment: .leading) {
                            GeometryReader { geo in
                                Rectangle()
                                    .frame(width: geo.size.width * checkProgress)
                            }
                        }
                }
            }
            .frame(width: 48, height: 48)
            .background(Color(hex: 0x454545))
            .clipShape(Circle())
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
        .frame(width: 26, height: 26)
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

/// Apple's per-song ring while an album is downloading: a 2pt outline, 12.67pt
/// across (x 965-1002 px at @3x), grey with the white arc filling clockwise
/// from the top — the same ring as the header's button at row scale. The row
/// keeps a 32pt tap/space cell so the title never moves when the ring becomes
/// Apple's offline disc once the file lands.
struct RowDownloadRing: View {
    /// 0...1 for this track's job.
    let progress: Double

    var body: some View {
        ZStack {
            // 116 grey over the row's #2D2D2D (45) = white at 0.34; the header
            // ring's track reads 0.30 over its lighter #454545 button.
            Circle()
                .stroke(.white.opacity(0.34), lineWidth: 2)
            Circle()
                .trim(from: 0, to: CGFloat(min(max(progress, 0.02), 1)))
                .stroke(.white, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
        .frame(width: 12.67, height: 12.67)
        // Same slot as the downloaded disc (12.5 wide): the old 32pt cell centred the
        // ring ~10pt left of where the disc lands (owner).
        .frame(width: 12.5, height: 32)
        .accessibilityLabel("Downloading for offline")
    }
}

// MARK: - Downloaded row indicator

/// Apple's per-row "this track is offline" mark: a filled disc with the
/// down arrow KNOCKED OUT of it (the glyph is a hole showing the row behind,
/// not a dark letter), 12.5pt across, sitting left of the row's dots.
struct DownloadedTrackDisc: View {
    var body: some View {
        Circle()
            .fill(Color(white: 0.52))
            .frame(width: 12.5, height: 12.5)
            .overlay {
                Image(systemName: DownloadMenuSymbol.name)
                    .font(.system(size: 7.4, weight: .bold))
                    .foregroundStyle(.black)
                    .blendMode(.destinationOut)
                    // The glyph's ink sat 1px left and 0.5px low of the disc's centre (measured @3x).
                    .offset(x: 1.0 / 3, y: -0.5 / 3)
            }
            .compositingGroup()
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

// MARK: - Pinned albums

/// Pin state for the album menu. Persisted so "Unpin Album" survives a
/// relaunch; the Library does not read it yet.
@MainActor
final class AlbumPinStore: ObservableObject {
    static let shared = AlbumPinStore()

    private static let defaultsKey = "amr.pinnedAlbums.v1"

    @Published private(set) var pinned: Set<String> =
        Set(FileDefaults.shared.stringArray(forKey: AlbumPinStore.defaultsKey) ?? [])

    static func key(title: String, artists: String) -> String {
        "\(title)|\(artists)"
    }

    func isPinned(_ key: String) -> Bool { pinned.contains(key) }

    func toggle(_ key: String) {
        if pinned.contains(key) {
            pinned.remove(key)
        } else {
            pinned.insert(key)
        }
        FileDefaults.shared.set(Array(pinned), forKey: Self.defaultsKey)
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
            Image(uiImage: UIImage(systemName: "trash")!
                .withTintColor(UIColor.systemRed.resolvedColor(with: UITraitCollection(userInterfaceStyle: .dark)),
                               renderingMode: .alwaysOriginal))
        }
    }
}

/// The one long-press menu for a library album, shared by Recently Added and
/// the Albums grid.
struct LocalAlbumMenu: View {
    let album: LocalAlbum
    let onAddToPlaylist: ([MediaItem]) -> Void
    let onDelete: (LocalAlbum) -> Void
    // Not observed: the menu is built on long-press, and player ticks
    // must not re-render the grids that host it.
    private let player = MusicBackend.shared.player

    private func start(shuffled: Bool) {
        guard !album.tracks.isEmpty else { return }
        if shuffled && !player.isShuffled { player.toggleShuffle() }
        let first = shuffled ? Int.random(in: 0..<album.tracks.count) : 0
        let tracks = album.tracks
        Task { try? await player.play(tracks[first], queue: tracks) }
    }

    var body: some View {
        Group {
            Button { start(shuffled: false) } label: { Label("Play", systemImage: "play.fill") }
            Button { player.playNext(album.tracks) } label: {
                Label("Play Next", systemImage: "text.line.first.and.arrowtriangle.forward")
            }
            Button { start(shuffled: true) } label: { Label("Shuffle", systemImage: "shuffle") }
            Divider()
            Button { onAddToPlaylist(album.tracks) } label: {
                Label("Add to Playlist…", systemImage: "text.badge.plus")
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
                        Label("Delete download", systemImage: DownloadMenuSymbol.name)
                    }
                } else {
                    Button {
                        let tracks = album.tracks, title = album.title
                        Task { await OfflineDownloadManager.shared.downloadBatch(tracks, label: title) }
                    } label: {
                        Label("Download Offline", systemImage: DownloadMenuSymbol.name)
                    }
                }
            }
            Button {
                // No vendor link exists for a local album — share a text card
                // with the FULL numbered tracklist in canonical play order.
                let list = AlbumPresentation.canonicalOrder(album.tracks).enumerated()
                    .map { "\($0.offset + 1). \($0.element.title)" }
                    .joined(separator: "\n")
                ShareKit.present(["\(album.title) — \(album.artistName)\n\n\(list)"])
            } label: {
                Label("Share Album", systemImage: "square.and.arrow.up")
            }
            Divider()
            Button(role: .destructive) { onDelete(album) } label: { DeleteFromLibraryLabel() }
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
            let archived = LibraryScanner.archiveAlbum(tracks: album.tracks)
            EmptiedFolderPrompt.shared.offer(archived.emptiedFolders)
            if archived.moved.isEmpty { nothingFound = true; return }
            // Every row of the album goes, not just the archived files': the
            // not-yet-downloaded stream rows stayed and auto-download fetched
            // them straight back.
            DatabaseStore.deleteFromDatabase(itemIDs: Set(album.tracks.map(\.id)))
        } else {
            DatabaseStore.deleteFromDatabase(itemIDs: Set(album.tracks.map(\.id)))
        }
        Task { await MediaLibrary.shared.refresh(forceScan: true) }
        onRemoved()
    }
}
