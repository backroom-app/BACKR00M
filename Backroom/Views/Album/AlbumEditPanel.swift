import LNPopupController
import Observation
import SwiftUI
import UIKit
import UniformTypeIdentifiers

enum AlbumEdits {
    static func storeCover(albumTitle: String, disc: Int,
                           _ makeData: @escaping @Sendable () async -> Data?) async -> URL? {
        let key = albumTitle.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let slot = key.isEmpty ? "custom.\(UUID().uuidString)" : key
        return await Work.background(.userInitiated) { () -> URL? in
            guard let data = ImageStore.pickedCover(await makeData()) else { return nil }
            return ArtworkStore.storeSlotArtwork(data: data, key: slot, disc: disc)
        }
    }

    @MainActor
    static func pastedCover() -> (@Sendable () async -> Data?)? {
        let board = UIPasteboard.general
        if let data = board.types.lazy.filter({ UTType($0)?.conforms(to: .image) == true })
            .compactMap({ board.data(forPasteboardType: $0) }).first(where: ImageStore.canDecode) {
            return { data }
        }
        guard let image = board.image,
              ArtworkLimits.canDecode(width: Int((image.size.width * image.scale).rounded(.up)),
                                      height: Int((image.size.height * image.scale).rounded(.up))) else { return nil }
        return { ImageStore.pastedPicture(image) }
    }

    @MainActor
    static func applyCover(_ file: URL, to album: LocalAlbum) {
        let current = DatabaseStore.loadTagOverrides()
        var updates: [String: DatabaseStore.TagOverride?] = [:]
        for track in album.tracks {
            var ov = current[DatabaseStore.overrideKey(for: track)] ?? DatabaseStore.TagOverride()
            ov.customArtworkPath = file.path
            updates[track.id] = .some(ov)
        }
        LibraryState.shared.apply(.tags(updates))
        LibraryState.shared.apply(.cover(albumID: album.id, file))
        refresh()
    }

    @MainActor
    static func resetTags(of album: LocalAlbum) {
        var updates: [String: DatabaseStore.TagOverride?] = [:]
        for track in album.tracks {
            updates[track.id] = .some(nil)
        }
        LibraryState.shared.apply(.tags(updates))
        Task {
            await LibraryWriter.settled()
            await MediaLibrary.shared.refreshAfterTagEdit()
        }
    }

    static func refresh() {
        Task {
            await LibraryWriter.settled()
            await MediaLibrary.shared.refresh()
        }
    }
}

@MainActor
@Observable
final class AlbumEditDraft {
    struct Fields: Equatable {
        var title = ""
        var artist = ""
        var genre = ""
        var year = ""
        var order: [String] = []
        var moves: [String: String] = [:]
    }

    let albumID: String
    private(set) var saved: Fields
    private var undoStack: [Fields] = []
    private var redoStack: [Fields] = []
    private var lastTextField: String?
    private var replaying = false

    var fields: Fields {
        didSet { record(oldValue) }
    }

    init(album: LocalAlbum) {
        albumID = album.id
        let start = Fields(
            title: album.title,
            artist: album.artistName,
            genre: album.tracks.compactMap(\.genre).first ?? "",
            year: album.tracks.compactMap(\.year).first.map(String.init) ?? "",
            order: AlbumPresentation.canonicalOrder(album.tracks).map(\.id))
        saved = start
        fields = start
    }

    var hasChanges: Bool { fields != saved }
    var canUndo: Bool { !undoStack.isEmpty }
    var canRedo: Bool { !redoStack.isEmpty }
    var staying: [String] { fields.order.filter { fields.moves[$0] == nil } }
    var leaving: [String] { fields.order.filter { fields.moves[$0] != nil } }

    func undo() {
        guard let previous = undoStack.popLast() else { return }
        redoStack.append(fields)
        replay(previous)
    }

    func redo() {
        guard let next = redoStack.popLast() else { return }
        undoStack.append(fields)
        replay(next)
    }

    func setOrder(_ ids: [String]) {
        let known = Set(fields.order)
        let rows = ids.filter { known.contains($0) && fields.moves[$0] == nil }
        fields.order = rows + staying.filter { !rows.contains($0) } + leaving
    }

    func send(_ songID: String, to albumID: String?) {
        fields.moves[songID] = albumID
    }

    func save() {
        let state = LibraryState.shared
        guard let album = state.album(albumID) else { return }
        let current = DatabaseStore.loadTagOverrides()
        let tracks = Dictionary(album.tracks.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
        let reordered = staying != saved.order.filter { fields.moves[$0] == nil }
        var updates: [String: DatabaseStore.TagOverride?] = [:]
        var numbers: [Int: Int] = [:]
        let title = fields.title.trimmingCharacters(in: .whitespacesAndNewlines)
        let artist = fields.artist.trimmingCharacters(in: .whitespacesAndNewlines)
        let genre = fields.genre.trimmingCharacters(in: .whitespacesAndNewlines)
        for id in staying {
            guard let track = tracks[id] else { continue }
            var ov = current[DatabaseStore.overrideKey(for: track)] ?? DatabaseStore.TagOverride()
            var touched = false
            if !title.isEmpty && title != saved.title { ov.albumTitle = title; touched = true }
            if !artist.isEmpty && artist != saved.artist { ov.albumArtistName = artist; touched = true }
            if !genre.isEmpty && genre != saved.genre { ov.genre = genre; touched = true }
            if fields.year != saved.year, let year = Int(fields.year) { ov.year = year; touched = true }
            if reordered {
                let disc = max(track.discNumber ?? 1, 1)
                numbers[disc, default: 0] += 1
                ov.trackNumber = numbers[disc]
                touched = true
            }
            if touched { updates[id] = .some(ov) }
        }
        var appended: [String: Int] = [:]
        for id in leaving {
            guard let track = tracks[id], let targetID = fields.moves[id],
                  let target = state.album(targetID) else { continue }
            var ov = current[DatabaseStore.overrideKey(for: track)] ?? DatabaseStore.TagOverride()
            ov.albumTitle = target.title
            ov.albumArtistName = target.artistName
            ov.discNumber = target.tracks.first?.discNumber
            appended[targetID, default: target.tracks.compactMap(\.trackNumber).max() ?? 0] += 1
            ov.trackNumber = appended[targetID]
            updates[id] = .some(ov)
        }
        if !updates.isEmpty {
            LibraryState.shared.apply(.tags(updates))
            AlbumEdits.refresh()
        }
        let kept = Fields(title: title.isEmpty ? saved.title : title,
                          artist: artist.isEmpty ? saved.artist : artist,
                          genre: genre.isEmpty ? saved.genre : genre,
                          year: Int(fields.year) == nil ? saved.year : fields.year,
                          order: staying, moves: [:])
        replaying = true
        fields = kept
        replaying = false
        saved = kept
        undoStack.removeAll()
        redoStack.removeAll()
        lastTextField = nil
    }

    private func replay(_ value: Fields) {
        replaying = true
        fields = value
        replaying = false
        lastTextField = nil
    }

    private func record(_ old: Fields) {
        guard !replaying, old != fields else { return }
        let field = Self.onlyTextChange(old, fields)
        if field == nil || field != lastTextField {
            undoStack.append(old)
            redoStack.removeAll()
        }
        lastTextField = field
    }

    private static func onlyTextChange(_ a: Fields, _ b: Fields) -> String? {
        guard a.order == b.order, a.moves == b.moves else { return nil }
        let changed = [("title", a.title != b.title), ("artist", a.artist != b.artist),
                       ("genre", a.genre != b.genre), ("year", a.year != b.year)].filter(\.1)
        return changed.count == 1 ? changed[0].0 : nil
    }
}

struct AlbumEditPanel: View {
    let draft: AlbumEditDraft
    var onReset: () -> Void = {}

    enum Tab: Hashable { case info, trim, merge }

    @State private var tab: Tab = .info
    private let state = LibraryState.shared

    private var album: LocalAlbum? { state.album(draft.albumID) }

    var body: some View {
        NavigationStack {
            Group {
                switch tab {
                case .info:
                    AlbumInfoEditor(draft: draft, onReset: onReset)
                case .trim:
                    TrimManagerView(scope: album.map { AlbumPresentation.canonicalOrder($0.tracks).map(\.id) } ?? [],
                                    title: album?.title ?? "")
                        .id(draft.albumID)
                case .merge:
                    AlbumMergerView(sourceAlbum: album)
                        .id(draft.albumID)
                }
            }
            .safeAreaInset(edge: .top, spacing: 0) {
                Picker("Section", selection: $tab) {
                    Text("Album Info").tag(Tab.info)
                    Text("Trim Silence").tag(Tab.trim)
                    Text("Merge").tag(Tab.merge)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, Design.Space.xl)
                .padding(.vertical, Design.Space.m)
            }
            .navigationTitle(album?.title ?? "")
            .navigationBarTitleDisplayMode(.inline)
            .hidesToolbarBackground()
            .toolbar {
                ToolbarItemGroup(placement: .topBarLeading) {
                    Button { draft.undo() } label: {
                        Image(icon: "arrow.uturn.backward")
                    }
                    .disabled(!draft.canUndo)
                    Button { draft.redo() } label: {
                        Image(icon: "arrow.uturn.forward")
                    }
                    .disabled(!draft.canRedo)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { draft.save() }
                        .fontWeight(.semibold)
                        .disabled(!draft.hasChanges)
                }
            }
        }
        .tint(nil)
        .preferredColorScheme(.dark)
    }
}

private struct AlbumInfoEditor: View {
    @Bindable var draft: AlbumEditDraft
    let onReset: () -> Void
    @State private var confirmReset = false
    private let state = LibraryState.shared

    var body: some View {
        Form {
            Section("Album") {
                field("Title", "Album Title", $draft.fields.title)
                field("Artist", "Album Artist", $draft.fields.artist)
                field("Genre", "Hip-Hop/Rap, Pop…", $draft.fields.genre)
                field("Year", "2026", $draft.fields.year)
                    .keyboardType(.numberPad)
            }

            if !draft.leaving.isEmpty {
                Section("Moving to Other Albums") {
                    ForEach(draft.leaving, id: \.self) { id in
                        leavingRow(id)
                    }
                }
            }

            ListActionSection {
                Button(role: .destructive) { confirmReset = true } label: {
                    Label("Reset to File Tags", icon: "arrow.counterclockwise")
                }
                .buttonStyle(.glassPill)
            }
        }
        .listBoxGap()
        .alert("Reset this album's tags?", isPresented: $confirmReset) {
            Button("Reset", role: .destructive) {
                if let album = state.album(draft.albumID) { AlbumEdits.resetTags(of: album) }
                onReset()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Every song goes back to the tags in its file.")
        }
    }

    private func field(_ label: String, _ prompt: String, _ text: Binding<String>) -> some View {
        LabeledContent(label) {
            TextField(prompt, text: text)
                .multilineTextAlignment(.trailing)
        }
    }

    private func leavingRow(_ id: String) -> some View {
        let song = state.song(id)
        let target = draft.fields.moves[id].flatMap(state.album)
        return SettingsSongRow(artwork: song?.artworkURL, title: song?.displayTitle ?? "",
                               subtitle: "To \(target?.title ?? "another album")") {
            Button("Keep") { draft.send(id, to: nil) }
                .buttonStyle(.glassPillCompact)
        }
    }
}

struct AlbumEditDot: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(icon: "pencil")
                .font(.title.weight(.semibold))
                .foregroundStyle(.white)
                .frame(width: Design.Album.editDotSide, height: Design.Album.editDotSide)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .glassEffect(.regular.interactive(), in: .circle)
    }
}

extension AlbumEditDraft {
    static func moveTargets(excluding albumID: String) -> [AlbumMoveTarget] {
        let state = LibraryState.shared
        let own = state.resolve(albumID)
        return state.albumIDs.compactMap(state.album)
            .filter { $0.id != own }
            .sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
            .map { AlbumMoveTarget(id: $0.id, title: $0.title) }
    }
}

@MainActor
@Observable
final class BottomChromeTop {
    var gap: CGFloat = 0
    @ObservationIgnored private weak var tabs: UITabBarController?
    @ObservationIgnored private var link: CADisplayLink?

    func attach(_ tabs: UITabBarController) {
        self.tabs = tabs
        guard link == nil else { return }
        let link = CADisplayLink(target: self, selector: #selector(tick))
        link.preferredFrameRateRange = CAFrameRateRange(minimum: 10, maximum: 20)
        link.add(to: .main, forMode: .common)
        self.link = link
    }

    func stop() {
        link?.invalidate()
        link = nil
    }

    @objc private func tick() {
        guard let tabs, let window = tabs.view.window else { return }
        var top = window.bounds.height
        let tabBar = tabs.tabBar
        if !tabBar.isHidden, tabBar.alpha > 0.01 {
            top = min(top, tabBar.convert(tabBar.bounds, to: window).minY)
        }
        if tabs.popupPresentationState != .barHidden {
            let bar = tabs.popupBar
            if bar.window != nil, !bar.isHidden, bar.alpha > 0.01 {
                top = min(top, bar.convert(bar.bounds, to: window).minY)
            }
        }
        let next = (window.bounds.height - top).rounded()
        if abs(next - gap) > 0.5 { gap = next }
    }
}

struct AlbumEditDotLayer: View {
    let shown: Bool
    let onTap: () -> Void
    @State private var chrome = BottomChromeTop()

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            Color.clear.allowsHitTesting(false)
            if shown {
                AlbumEditDot(action: onTap)
                    .transition(.scale(scale: 0.4, anchor: .bottom).combined(with: .opacity))
            }
        }
        .padding(.trailing, Design.Page.side)
        .padding(.bottom, chrome.gap + Design.Album.editDotLift)
        .animation(.spring(response: 0.42, dampingFraction: 0.86), value: chrome.gap)
        .animation(.spring(response: 0.45, dampingFraction: 0.8), value: shown)
        .ignoresSafeArea()
        .background {
            if shown { TabBarControllerProbe { chrome.attach($0) } }
        }
        .onChange(of: shown) { _, now in if !now { chrome.stop() } }
        .onDisappear { chrome.stop() }
    }
}
