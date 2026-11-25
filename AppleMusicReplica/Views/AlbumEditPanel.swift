import Observation
import SwiftUI

enum AlbumEdits {
    static func storeCover(albumTitle: String, disc: Int,
                           _ makeData: @escaping @Sendable () async -> Data?) async -> URL? {
        let key = albumTitle.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let slot = key.isEmpty ? "custom.\(UUID().uuidString)" : key
        return await Work.background(.userInitiated) { () -> URL? in
            guard let data = await makeData() else { return nil }
            return ArtworkStore.storeSlotArtwork(data: data, key: slot, disc: disc)
        }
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

    func moveSongs(from source: IndexSet, to destination: Int) {
        var rows = staying
        rows.move(fromOffsets: source, toOffset: destination)
        fields.order = rows + leaving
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
        for id in staying {
            guard let track = tracks[id] else { continue }
            var ov = current[DatabaseStore.overrideKey(for: track)] ?? DatabaseStore.TagOverride()
            var touched = false
            let title = fields.title.trimmingCharacters(in: .whitespacesAndNewlines)
            let artist = fields.artist.trimmingCharacters(in: .whitespacesAndNewlines)
            let genre = fields.genre.trimmingCharacters(in: .whitespacesAndNewlines)
            if !title.isEmpty && title != saved.title { ov.albumTitle = title; touched = true }
            if !artist.isEmpty && artist != saved.artist { ov.albumArtistName = artist; touched = true }
            if !genre.isEmpty && genre != saved.genre { ov.genre = genre; touched = true }
            if fields.year != saved.year, let year = Int(fields.year) { ov.year = year; touched = true }
            if reordered {
                let disc = track.discNumber ?? 1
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
        let kept = Fields(title: fields.title, artist: fields.artist, genre: fields.genre,
                          year: fields.year, order: staying, moves: [:])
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
    let onCollapse: () -> Void

    enum Tab: Hashable { case info, trim }

    @State private var tab: Tab = .info
    @State private var showMerge = false
    private let state = LibraryState.shared

    private var album: LocalAlbum? { state.album(draft.albumID) }

    var body: some View {
        NavigationStack {
            Group {
                switch tab {
                case .info:
                    AlbumInfoEditor(draft: draft, onMergeAll: { showMerge = true })
                case .trim:
                    TrimManagerView(scope: album.map { AlbumPresentation.canonicalOrder($0.tracks).map(\.id) } ?? [],
                                    title: album?.title ?? "")
                        .id(draft.albumID)
                }
            }
            .safeAreaInset(edge: .top, spacing: 0) {
                Picker("Section", selection: $tab) {
                    Text("Album Info").tag(Tab.info)
                    Text("Trim Silence").tag(Tab.trim)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
            }
            .scrollContentBackground(.hidden)
            .containerBackground(.clear, for: .navigation)
            .navigationTitle(album?.title ?? "")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
            .toolbar {
                ToolbarItemGroup(placement: .topBarLeading) {
                    Button(action: onCollapse) {
                        Image(systemName: "arrow.down.right.and.arrow.up.left")
                    }
                    Button { draft.undo() } label: {
                        Image(systemName: "arrow.uturn.backward")
                    }
                    .disabled(!draft.canUndo)
                    Button { draft.redo() } label: {
                        Image(systemName: "arrow.uturn.forward")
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
        .sheet(isPresented: $showMerge) {
            AlbumMergerSheet(sourceAlbum: album)
        }
    }
}

private struct AlbumInfoEditor: View {
    @Bindable var draft: AlbumEditDraft
    let onMergeAll: () -> Void
    @State private var confirmReset = false
    private let state = LibraryState.shared

    private var otherAlbums: [LocalAlbum] {
        state.albumIDs.compactMap(state.album)
            .filter { $0.id != state.resolve(draft.albumID) }
            .sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
    }

    var body: some View {
        Form {
            Section("Album") {
                field("Title", "Album Title", $draft.fields.title)
                field("Artist", "Album Artist", $draft.fields.artist)
                field("Genre", "Hip-Hop/Rap, Pop…", $draft.fields.genre)
                field("Year", "2026", $draft.fields.year)
                    .keyboardType(.numberPad)
            }

            Section {
                ForEach(Array(draft.staying.enumerated()), id: \.element) { index, id in
                    songRow(id, number: index + 1)
                }
                .onMove { draft.moveSongs(from: $0, to: $1) }
            } header: {
                Text("Songs")
            } footer: {
                Text("Drag to reorder. Tap the arrow on a song to move it to another album.")
            }

            if !draft.leaving.isEmpty {
                Section("Moving Out") {
                    ForEach(draft.leaving, id: \.self) { id in
                        leavingRow(id)
                    }
                }
            }

            ListActionSection {
                Button(action: onMergeAll) {
                    Label("Merge Into Another Album", systemImage: "arrow.triangle.merge")
                }
                .buttonStyle(.glassPill)
            }

            ListActionSection {
                Button(role: .destructive) { confirmReset = true } label: {
                    Label("Reset to File Tags", systemImage: "arrow.counterclockwise")
                }
                .buttonStyle(.glassPill)
            }
        }
        .listBoxGap()
        .environment(\.editMode, .constant(.active))
        .alert("Reset this album's tags?", isPresented: $confirmReset) {
            Button("Reset", role: .destructive) {
                if let album = state.album(draft.albumID) { AlbumEdits.resetTags(of: album) }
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

    private func songRow(_ id: String, number: Int) -> some View {
        let song = state.song(id)
        return HStack(spacing: 12) {
            Text("\(number)")
                .font(.subheadline.monospacedDigit())
                .foregroundStyle(.secondary)
                .frame(minWidth: 20, alignment: .trailing)
            VStack(alignment: .leading, spacing: 2) {
                Text(song?.displayTitle ?? "")
                    .lineLimit(1)
                Text(song?.displayArtist ?? "")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 8)
            Menu {
                Section("Move to Album") {
                    ForEach(otherAlbums) { target in
                        Button(target.title) { draft.send(id, to: target.id) }
                    }
                }
            } label: {
                Image(systemName: "arrow.right.circle")
                    .font(.title3)
                    .foregroundStyle(.secondary)
            }
            .tint(.primary)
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
        .moveDisabled(true)
    }
}

enum AlbumEditDockSize { case dot, half, full }

struct AlbumEditDock: View {
    let draft: AlbumEditDraft
    @Binding var size: AlbumEditDockSize
    let onClose: () -> Void

    @Namespace private var glass
    @State private var pull: CGFloat = 0

    private let morph = Animation.spring(response: 0.45, dampingFraction: 0.82)

    var body: some View {
        GeometryReader { geo in
            GlassEffectContainer {
                ZStack(alignment: .bottomTrailing) {
                    Color.clear
                    if size == .dot {
                        dot
                    } else {
                        panel(in: geo.size)
                    }
                }
            }
        }
    }

    private var dot: some View {
        Button {
            withAnimation(morph) { size = .half }
        } label: {
            Image(systemName: "pencil")
                .font(.title.weight(.semibold))
                .foregroundStyle(.white)
                .frame(width: 66, height: 66)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .glassEffect(.regular.interactive(), in: .circle)
        .glassEffectID("edit", in: glass)
        .padding(.trailing, 20)
        .padding(.bottom, 12)
    }

    private func panel(in space: CGSize) -> some View {
        let full = space.height - 8
        let half = min(full, space.height * 0.52)
        let base = size == .full ? full : half
        let height = min(full, max(120, base - pull))
        return VStack(spacing: 0) {
            Capsule()
                .fill(.secondary)
                .frame(width: 36, height: 5)
                .padding(.top, 8)
                .padding(.bottom, 2)
                .frame(maxWidth: .infinity)
                .contentShape(Rectangle())
                .gesture(resize(half: half, full: full))
            AlbumEditPanel(draft: draft, onCollapse: { withAnimation(morph) { size = .dot } })
        }
        .frame(height: height)
        .frame(maxWidth: .infinity)
        .clipShape(.rect(cornerRadius: 32, style: .continuous))
        .glassCard()
        .glassEffectID("edit", in: glass)
        .padding(.horizontal, 8)
    }

    private func resize(half: CGFloat, full: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 4, coordinateSpace: .global)
            .onChanged { pull = $0.translation.height }
            .onEnded { value in
                let moved = value.predictedEndTranslation.height
                withAnimation(morph) {
                    pull = 0
                    if moved < -80 {
                        size = .full
                    } else if moved > 80 {
                        if size == .full { size = .half } else { onClose() }
                    }
                }
            }
    }
}
