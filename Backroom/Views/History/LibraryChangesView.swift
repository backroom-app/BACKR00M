import SwiftUI

struct LibraryChangesView: View {
    private let history = HistoryStore.shared

    private var groups: [(day: Date, changes: [LibraryOperation])] {
        let calendar = Calendar.current
        var result: [(day: Date, changes: [LibraryOperation])] = []
        for change in history.ledger.changes {
            let day = calendar.startOfDay(for: change.at)
            if let last = result.last, last.day == day {
                result[result.count - 1].changes.append(change)
            } else {
                result.append((day, [change]))
            }
        }
        return result
    }

    var body: some View {
        List {
            let deleted = history.ledger.deletedPlaylists
            if !deleted.isEmpty {
                Section("Deleted Playlists") {
                    ForEach(deleted) { tombstone in
                        NavigationLink {
                            PlaylistHistoryView(playlistID: tombstone.playlistID)
                        } label: {
                            deletedRow(tombstone)
                        }
                        .listRowBackground(Color.black)
                    }
                }
            }
            ForEach(groups, id: \.day) { group in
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
            if !history.isLoaded {
                ProgressView()
            } else if history.ledger.changes.isEmpty {
                ContentUnavailableView("No Library Changes", icon: "music.note.list",
                                       description: Text("Changes to your playlists show up here so you can undo them later."))
            }
        }
    }

    private func deletedRow(_ tombstone: RevisionHeader) -> some View {
        let name = history.ledger.revisions(of: tombstone.playlistID).first { !$0.isDeleted }?.name ?? "Playlist"
        return VStack(alignment: .leading, spacing: 2) {
            Text(name)
            Text("Deleted \(HistoryText.shortDay(tombstone.at))")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    private func changeRow(_ change: LibraryOperation) -> some View {
        let undone = history.ledger.undoneBy(change.id) != nil
        return HStack(spacing: 12) {
            Image(icon: Self.icon(change.kind))
                .font(.body)
                .foregroundStyle(.secondary)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text(OperationText.describe(change))
                    .foregroundStyle(undone ? Color.secondary : Color.primary)
                    .lineLimit(2)
                Text(undone ? "\(HistoryText.time(change.at)) · Undone" : HistoryText.time(change.at))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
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
                            Label(operation.kind == .undo ? "Redo" : "Undo", icon: "arrow.uturn.backward")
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
        .scrollContentBackground(.hidden)
        .background(Color.black.ignoresSafeArea())
        .navigationTitle("Change")
        .navigationBarTitleDisplayMode(.inline)
        .hidesToolbarBackground()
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
        let title = side.oldName.map { "\($0) → \(side.name)" } ?? side.name
        Section {
            if side.exists {
                NavigationLink("Playlist History") {
                    PlaylistHistoryView(playlistID: side.playlistID)
                }
            }
            songList("Added", side.added, key: "\(side.id)-added")
            songList("Removed", side.removed, key: "\(side.id)-removed")
            if side.moved > 0 {
                Text("\(OperationText.songs(side.moved)) moved within the playlist")
                    .foregroundStyle(.secondary)
            }
        } header: {
            Text(title)
        }
    }

    @ViewBuilder private func songList(_ label: String, _ ids: [String], key: String) -> some View {
        if !ids.isEmpty {
            let open = expanded.contains(key)
            Text("\(label): \(OperationText.songs(ids.count))")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)
            ForEach(Array((open ? ids : Array(ids.prefix(Self.preview))).enumerated()), id: \.offset) { _, id in
                HistorySongRow(item: items[id], fallbackTitle: "Unknown Song", available: items[id] != nil)
            }
            if ids.count > Self.preview {
                ShowAllButton(count: ids.count, expanded: Binding(
                    get: { open },
                    set: { if $0 { expanded.insert(key) } else { expanded.remove(key) } }))
                .frame(maxWidth: .infinity)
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
