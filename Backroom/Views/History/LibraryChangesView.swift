import SwiftUI

struct LibraryChangesView: View {
    private let history = HistoryStore.shared
    @State private var deletedCovers: [UUID: [MediaItem]] = [:]
    @State private var groups: [ChangeDay]?

    struct ChangeDay: Sendable {
        let day: Date
        var changes: [LibraryOperation]

        static func grouped(_ operations: [LibraryOperation], calendar: Calendar = .current) -> [ChangeDay] {
            var result: [ChangeDay] = []
            for change in operations where change.kind != .baseline {
                let day = calendar.startOfDay(for: change.at)
                if let last = result.last, last.day == day {
                    result[result.count - 1].changes.append(change)
                } else {
                    result.append(ChangeDay(day: day, changes: [change]))
                }
            }
            return result
        }
    }

    var body: some View {
        List {
            let deleted = history.ledger.deletedPlaylists
            if !deleted.isEmpty {
                Section("Recently Deleted") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(deleted) { tombstone in
                                NavigationLink {
                                    PlaylistHistoryView(playlistID: tombstone.playlistID)
                                } label: {
                                    deletedCard(tombstone)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.black)
                    .listRowSeparator(.hidden)
                }
            }
            ForEach(groups ?? [], id: \.day) { group in
                Section(HistoryText.day(group.day)) {
                    ForEach(group.changes) { change in
                        NavigationLink {
                            LibraryChangeDetailView(operationID: change.id)
                        } label: {
                            changeRow(change)
                        }
                        .listRowBackground(Color.black)
                    }
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .overlay {
            if !history.isLoaded || groups == nil {
                ProgressView()
            } else if groups?.isEmpty == true {
                ContentUnavailableView("No Library Changes", icon: "music.note.list",
                                       description: Text("Changes to your playlists show up here so you can undo them later."))
            }
        }
        .task(id: history.revision) {
            let operations = history.ledger.index.operations
            let built = await Work.background(.userInitiated) { ChangeDay.grouped(operations.reversed()) }
            guard !Task.isCancelled else { return }
            groups = built
            await loadDeletedCovers()
        }
    }

    private func loadDeletedCovers() async {
        for tombstone in history.ledger.deletedPlaylists where deletedCovers[tombstone.playlistID] == nil {
            guard let last = history.ledger.revisions(of: tombstone.playlistID).first(where: { !$0.isDeleted }),
                  case .state(let state) = await history.rebuild(last.id) else { continue }
            let found = await history.items(Array(state.items.prefix(Self.coverSongs)))
            deletedCovers[tombstone.playlistID] = state.items.prefix(Self.coverSongs).compactMap { found[$0] }
        }
    }

    private static let coverSongs = 12

    private func deletedCard(_ tombstone: RevisionHeader) -> some View {
        let name = history.ledger.revisions(of: tombstone.playlistID).first { !$0.isDeleted }?.name ?? "Playlist"
        return VStack(alignment: .leading, spacing: 4) {
            ChangeCover(items: deletedCovers[tombstone.playlistID] ?? [], icon: nil, size: 104)
            Text(name)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
                .lineLimit(1)
            Text("Deleted \(HistoryText.shortDay(tombstone.at))")
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
        .frame(width: 104, alignment: .leading)
        .padding(.vertical, 6)
    }

    private func changeRow(_ change: LibraryOperation) -> some View {
        let undone = history.ledger.undoneBy(change.id) != nil
        return HStack(spacing: 12) {
            ChangeCover(items: coverItems(change), icon: Self.icon(change.kind), size: 52, tone: undone ? nil : Self.tone(change.summary))
            VStack(alignment: .leading, spacing: 2) {
                Text(change.summary.playlist)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(undone ? Color.secondary : Color.primary)
                    .lineLimit(1)
                Text(OperationText.action(change))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 8)
            VStack(alignment: .trailing, spacing: 4) {
                Text(HistoryText.time(change.at))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                if undone {
                    HStack(spacing: 3) {
                        Image(icon: "arrow.uturn.backward")
                        Text(OperationText.undoneNote(change.kind))
                    }
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 2)
                    .background(Capsule().fill(Color(uiColor: .tertiarySystemFill)))
                }
            }
        }
        .padding(.vertical, 2)
    }

    private func coverItems(_ change: LibraryOperation) -> [MediaItem] {
        let playlists = change.playlists.compactMap { PlaylistStore.shared.playlist($0) }
        let main = playlists.first { $0.name == change.summary.playlist } ?? playlists.first
        return main?.items ?? []
    }

    static func tone(_ summary: OperationSummary) -> Color? {
        switch (summary.added > 0, summary.removed > 0) {
        case (true, false): Palette.success
        case (false, true): Palette.removed
        default: nil
        }
    }

    static func icon(_ kind: LibraryOperation.Kind) -> String {
        switch kind {
        case .create: "plus.rectangle.on.rectangle"
        case .delete: "trash"
        case .rename: "pencil"
        case .add: "text.badge.plus"
        case .remove: "text.badge.minus"
        case .reorder: "arrow.up.arrow.down"
        case .move: "arrow.right.circle"
        case .restore: "clock.arrow.circlepath"
        case .undo: "arrow.uturn.backward"
        case .edit, .baseline: "music.note.list"
        }
    }
}

struct LibraryChangeDetailView: View {
    let operationID: UUID
    private let history = HistoryStore.shared

    struct Side: Identifiable {
        let id: UUID
        let playlistID: UUID
        let name: String
        let oldName: String?
        let added: [String]
        let removed: [String]
        let moved: Int
        let exists: Bool
    }

    @State private var sides: [Side] = []
    @State private var items: [String: MediaItem] = [:]
    @State private var expanded: Set<String> = []
    @State private var outcome: HistoryStore.Outcome?
    @State private var working = false
    @State private var unreadable = false
    @State private var historyOf: UUID?

    private static let preview = 10

    private var operation: LibraryOperation? { history.ledger.operation(operationID) }

    var body: some View {
        List {
            if let operation {
                Section {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(OperationText.describe(operation))
                            .font(.headline)
                        Text(operation.at.formatted(date: .complete, time: .shortened))
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    ForEach(OperationText.detail(operation.summary), id: \.self) { line in
                        Text(line).foregroundStyle(.secondary)
                    }
                    if let undoneBy = history.ledger.undoneBy(operationID), let undo = history.ledger.operation(undoneBy) {
                        Text("Undone \(HistoryText.shortDay(undo.at)) at \(HistoryText.time(undo.at))")
                            .foregroundStyle(.secondary)
                    }
                    if let target = operation.undoes, let original = history.ledger.operation(target) {
                        NavigationLink("Undid: \(OperationText.describe(original))") {
                            LibraryChangeDetailView(operationID: target)
                        }
                    }
                }
                if canUndo(operation) {
                    ListActionSection(footer: unreadable ? "Part of this change could not be read." : nil) {
                        Button {
                            undo()
                        } label: {
                            Text(operation.kind == .undo ? "Redo" : "Undo")
                        }
                        .buttonStyle(.universal)
                        .disabled(working || unreadable)
                    }
                }
                ForEach(sides) { side in
                    sideSections(side)
                }
            }
        }
        .listStyle(.insetGrouped)
        .listBoxGap()
        .scrollContentBackground(.hidden)
        .background(Color.black.ignoresSafeArea())
        .navigationTitle("Change")
        .navigationBarTitleDisplayMode(.inline)
        .hidesToolbarBackground()
        .toolbar {
            let open = sides.filter(\.exists)
            if !open.isEmpty {
                ToolbarItem(placement: .topBarTrailing) {
                    TopBarMenu(systemName: "ellipsis", label: "More") {
                        ForEach(open) { side in
                            Button("“\(side.name)” History", icon: "clock.arrow.circlepath") { historyOf = side.playlistID }
                        }
                    }
                }
            }
        }
        .navigationDestination(item: $historyOf) { PlaylistHistoryView(playlistID: $0) }
        .overlay {
            if operation == nil, history.isLoaded {
                ContentUnavailableView("Change Unavailable", icon: "exclamationmark.triangle",
                                       description: Text("This change is no longer in your history."))
            }
        }
        .alert(outcome.map(HistoryOutcomeAlert.title) ?? "",
               isPresented: Binding(get: { outcome != nil }, set: { if !$0 { outcome = nil } })) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(outcome?.message ?? "")
        }
        .task(id: history.revision) { await load() }
    }

    private func canUndo(_ operation: LibraryOperation) -> Bool {
        operation.kind != .baseline && history.ledger.undoneBy(operation.id) == nil
    }

    @ViewBuilder private func sideSections(_ side: Side) -> some View {
        songSection("Added to \(side.name)", side.added, key: "\(side.id)-added")
        songSection("Removed from \(side.name)", side.removed, key: "\(side.id)-removed")
        if side.moved > 0, side.added.isEmpty, side.removed.isEmpty {
            Section(side.name) {
                Text("\(OperationText.songs(side.moved)) moved within the playlist")
                    .foregroundStyle(.secondary)
            }
        }
    }

    @ViewBuilder private func songSection(_ title: String, _ ids: [String], key: String) -> some View {
        if !ids.isEmpty {
            let open = expanded.contains(key)
            Section {
                ForEach(Array((open ? ids : Array(ids.prefix(Self.preview))).enumerated()), id: \.offset) { _, id in
                    HistorySongRow(item: items[id], fallbackTitle: "Unknown Song", available: items[id] != nil)
                }
                .listRowInsets(VersionRow.insets)
            } header: {
                HStack {
                    Text(title)
                    Spacer(minLength: 8)
                    Text(OperationText.songs(ids.count))
                }
            } footer: {
                if ids.count > Self.preview {
                    ShowAllButton(count: ids.count, expanded: Binding(
                        get: { open },
                        set: { if $0 { expanded.insert(key) } else { expanded.remove(key) } }))
                    .frame(maxWidth: .infinity)
                }
            }
        }
    }

    private func load() async {
        guard let operation else { return }
        var built: [Side] = []
        var wanted: [String] = []
        var failed = false
        for revisionID in operation.revisions {
            guard let header = history.ledger.header(revisionID) else { continue }
            let after = await history.rebuild(revisionID)
            var before: LibraryLedger.Rebuilt = .deleted
            if let parent = header.parent { before = await history.rebuild(parent) }
            if case .unreadable = after { failed = true }
            if case .unreadable = before { failed = true }
            let afterState = Self.state(after)
            let beforeState = Self.state(before)
            let afterItems = afterState?.items ?? []
            let beforeItems = beforeState?.items ?? []
            let beforeSet = Set(beforeItems)
            let afterSet = Set(afterItems)
            let added = operation.kind == .baseline ? [] : afterItems.filter { !beforeSet.contains($0) }
            let removed = beforeItems.filter { !afterSet.contains($0) }
            wanted += added + removed
            var renamed: String?
            if let old = beforeState, let new = afterState, old.name != new.name { renamed = old.name }
            built.append(Side(id: revisionID, playlistID: header.playlistID,
                              name: afterState?.name ?? beforeState?.name ?? operation.summary.playlist,
                              oldName: renamed, added: added, removed: removed,
                              moved: PlaylistMerge.movedCount(from: beforeItems, to: afterItems),
                              exists: history.ledger.head(of: header.playlistID)?.isDeleted == false))
        }
        sides = built
        unreadable = failed
        items = await history.items(Array(Set(wanted)))
    }

    private static func state(_ rebuilt: LibraryLedger.Rebuilt) -> PlaylistState? {
        if case .state(let state) = rebuilt { return state }
        return nil
    }

    private func undo() {
        working = true
        Task {
            outcome = await history.undo(operationID)
            working = false
        }
    }
}

struct ChangeCover: View {
    static let badgeOverhang: CGFloat = 5
    let items: [MediaItem]
    let icon: String?
    let size: CGFloat
    var tone: Color?

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            Group {
                if items.contains(where: { $0.artworkURL != nil }) {
                    MosaicArtworkView(items: items, size: size)
                } else {
                    RoundedRectangle(cornerRadius: size * 0.12)
                        .fill(Color(uiColor: .secondarySystemFill))
                        .overlay {
                            Image(icon: "music.note.list")
                                .font(size > 80 ? .largeTitle : .title3)
                                .foregroundStyle(.secondary)
                        }
                }
            }
            .frame(width: size, height: size)
            .clipShape(RoundedRectangle(cornerRadius: size * 0.12))
            .frame(width: size + (icon == nil ? 0 : Self.badgeOverhang),
                   height: size + (icon == nil ? 0 : Self.badgeOverhang), alignment: .topLeading)
            if let icon {
                Image(icon: icon)
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(.white)
                    .frame(width: 22, height: 22)
                    .background(Circle().fill(tone ?? Color(uiColor: .systemGray3)))
                    .overlay(Circle().stroke(Color.black, lineWidth: 2))
            }
        }
        .accessibilityHidden(true)
    }
}
