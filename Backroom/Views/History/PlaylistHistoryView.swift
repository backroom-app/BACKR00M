import SwiftUI

struct PlaylistHistoryView: View {
    let playlistID: UUID
    private let history = HistoryStore.shared
    @State private var naming = false
    @State private var draftName = ""
    @State private var renaming: NamedSnapshot?
    @State private var confirmErase = false
    @Environment(\.dismiss) private var dismiss

    private var revisions: [RevisionHeader] { history.ledger.revisions(of: playlistID) }
    private var snapshots: [NamedSnapshot] { history.ledger.snapshots(of: playlistID) }
    private var name: String { revisions.first { !$0.isDeleted }?.name ?? "Playlist" }
    private var isDeleted: Bool { revisions.first?.isDeleted == true }

    var body: some View {
        List {
            if !snapshots.isEmpty {
                Section("Named Versions") {
                    ForEach(snapshots) { snapshot in
                        NavigationLink {
                            RevisionDetailView(revisionID: snapshot.revision, label: snapshot.name)
                        } label: {
                            VersionRow(icon: "tag", title: snapshot.name, line: snapshotLine(snapshot))
                        }
                        .contextMenu {
                            Button("Rename", icon: "pencil") {
                                draftName = snapshot.name
                                renaming = snapshot
                            }
                            Button("Remove Name", icon: "tag.slash", role: .destructive) { history.removeSnapshot(snapshot.id) }
                        }
                    }
                }
            }
            Section(isDeleted ? "Versions Before It Was Deleted" : "Versions") {
                ForEach(Array(revisions.enumerated()), id: \.element.id) { offset, revision in
                    if revision.isDeleted {
                        VersionRow(icon: "trash", title: "Deleted",
                                   line: "\(HistoryText.shortDay(revision.at).capitalized) at \(HistoryText.time(revision.at))", dimmed: true)
                    } else {
                        NavigationLink {
                            RevisionDetailView(revisionID: revision.id, label: nil)
                        } label: {
                            revisionRow(revision, isCurrent: offset == 0)
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(Color.black.ignoresSafeArea())
        .navigationTitle(name)
        .navigationBarTitleDisplayMode(.inline)
        .hidesToolbarBackground()
        .overlay {
            if !history.isLoaded {
                ProgressView()
            } else if revisions.isEmpty {
                ContentUnavailableView("No History Yet", icon: "clock.arrow.circlepath",
                                       description: Text("Earlier versions of this playlist show up here after you change it."))
            }
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                TopBarMenu(systemName: "ellipsis", label: "More") {
                    if !isDeleted {
                        Button("Name This Version…", icon: "tag") {
                            draftName = ""
                            naming = true
                        }
                    }
                    Button("Erase This Playlist's History…", icon: "trash", role: .destructive) { confirmErase = true }
                }
            }
        }
        .alert("Name This Version", isPresented: $naming) {
            TextField("Name", text: $draftName)
            Button("Save") { history.addSnapshot(named: draftName, playlist: playlistID) }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("A name like “Before cleanup” makes this version easy to find later.")
        }
        .alert("Rename Version", isPresented: Binding(get: { renaming != nil }, set: { if !$0 { renaming = nil } })) {
            TextField("Name", text: $draftName)
            Button("Save") {
                if let renaming { history.renameSnapshot(renaming.id, to: draftName) }
                renaming = nil
            }
            Button("Cancel", role: .cancel) { renaming = nil }
        }
        .alert("Erase History?", isPresented: $confirmErase) {
            Button("Erase", role: .destructive) {
                history.erasePlaylistHistory(playlistID)
                if isDeleted { dismiss() }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text(isDeleted ? "Every saved version of this deleted playlist is erased and it can't be brought back."
                 : "Earlier versions of this playlist are erased. The playlist stays as it is now.")
        }
    }

    private func snapshotLine(_ snapshot: NamedSnapshot) -> String {
        let count = history.ledger.header(snapshot.revision).map { OperationText.songs($0.count) } ?? ""
        return [HistoryText.stamp(snapshot.at), count].filter { !$0.isEmpty }.joined(separator: " · ")
    }

    private func revisionRow(_ revision: RevisionHeader, isCurrent: Bool) -> some View {
        let change = history.ledger.operation(revision.operation)
        let action = change.map(OperationText.action) ?? "Saved"
        let when = HistoryText.stamp(revision.at)
        let before = revision.parent.flatMap { history.ledger.header($0) }.map(\.count)
        return VersionRow(icon: change.map { LibraryChangesView.icon($0.kind) } ?? "music.note.list",
                          title: isCurrent ? "Current Version" : action,
                          line: isCurrent ? "\(action) · \(when)" : when,
                          count: revision.count, delta: before.map { revision.count - $0 } ?? revision.count,
                          current: isCurrent)
    }
}

struct VersionRow: View {
    static let side: CGFloat = 44
    let icon: String
    let title: String
    let line: String
    var count: Int?
    var delta: Int?
    var current = false
    var dimmed = false

    private var tone: Color? {
        guard let delta, delta != 0 else { return nil }
        return delta > 0 ? Palette.success : Palette.removed
    }

    var body: some View {
        HStack(spacing: 12) {
            Image(icon: icon)
                .font(.body.weight(.semibold))
                .foregroundStyle(tone ?? Color.white)
                .frame(width: Self.side, height: Self.side)
                .background(RoundedRectangle(cornerRadius: 6).fill((tone ?? Color(uiColor: .systemGray3)).opacity(tone == nil ? 1 : 0.22)))
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.body.weight(current ? .semibold : .regular))
                    .foregroundStyle(dimmed ? Color.secondary : Color.primary)
                    .lineLimit(1)
                Text(line)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 8)
            VStack(alignment: .trailing, spacing: 2) {
                if let count {
                    Text("\(count)")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                        .accessibilityLabel(OperationText.songs(count))
                }
                if let delta, delta != 0, let tone {
                    Text(delta > 0 ? "+\(delta)" : "−\(-delta)")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(tone)
                        .monospacedDigit()
                }
            }
        }
    }
}

struct RevisionDetailView: View {
    let revisionID: UUID
    let label: String?
    private let history = HistoryStore.shared
    private let playlists = LibraryState.shared
    private let store = PlaylistStore.shared
    @State private var state: PlaylistState?
    @State private var previous: PlaylistState?
    @State private var failed = false
    @State private var items: [String: MediaItem] = [:]
    @State private var available: Set<String> = []
    @State private var outcome: HistoryStore.Outcome?
    @State private var naming = false
    @State private var draftName = ""
    @State private var showAll = false

    private static let preview = 50

    private var header: RevisionHeader? { history.ledger.header(revisionID) }
    private var isCurrent: Bool { history.ledger.head(of: header?.playlistID ?? UUID())?.id == revisionID }
    private var currentIDs: Set<String> {
        Set(header.map { playlists.playlists[$0.playlistID.uuidString] ?? [] } ?? [])
    }

    var body: some View {
        List {
            if let state, let header {
                Section {
                    LabeledContent("Saved", value: header.at.formatted(date: .abbreviated, time: .shortened))
                    LabeledContent("Songs", value: "\(state.items.count)")
                    if let label { LabeledContent("Name", value: label) }
                    let unavailable = state.items.filter { !available.contains($0) }.count
                    if unavailable > 0 { LabeledContent("Unavailable", value: OperationText.songs(unavailable)) }
                    changeLines
                }
                ListActionSection {
                    VStack(spacing: 10) {
                        Button {
                            play(state)
                        } label: {
                            Label("Play This Version", icon: "play.fill")
                        }
                        .buttonStyle(.universal)
                        .disabled(available.isEmpty)
                        if !isCurrent {
                            Button {
                                restore()
                            } label: {
                                Label("Restore This Version", icon: "clock.arrow.circlepath")
                            }
                            .buttonStyle(.universal)
                        }
                    }
                }
                Section(state.items.isEmpty ? "No Songs" : "Songs") {
                    let shown = showAll ? state.items : Array(state.items.prefix(Self.preview))
                    ForEach(Array(shown.enumerated()), id: \.offset) { _, id in
                        song(id)
                    }
                    if state.items.count > Self.preview {
                        ShowAllButton(count: state.items.count, expanded: $showAll)
                            .frame(maxWidth: .infinity)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(Color.black.ignoresSafeArea())
        .navigationTitle(label ?? state?.name ?? "Version")
        .navigationBarTitleDisplayMode(.inline)
        .hidesToolbarBackground()
        .overlay {
            if failed {
                ContentUnavailableView("Version Unavailable", icon: "exclamationmark.triangle",
                                       description: Text("This version could not be read."))
            } else if state == nil {
                ProgressView()
            }
        }
        .toolbar {
            if state != nil, label == nil {
                ToolbarItem(placement: .topBarTrailing) {
                    TopBarMenu(systemName: "ellipsis", label: "More") {
                        Button("Name This Version…", icon: "tag") {
                            draftName = ""
                            naming = true
                        }
                    }
                }
            }
        }
        .alert("Name This Version", isPresented: $naming) {
            TextField("Name", text: $draftName)
            Button("Save") {
                if let header { history.addSnapshot(named: draftName, playlist: header.playlistID, revision: revisionID) }
            }
            Button("Cancel", role: .cancel) {}
        }
        .alert(outcome.map(HistoryOutcomeAlert.title) ?? "",
               isPresented: Binding(get: { outcome != nil }, set: { if !$0 { outcome = nil } })) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(outcome?.message ?? "")
        }
        .task(id: revisionID) { await load() }
    }

    @ViewBuilder private var changeLines: some View {
        if let state, let previous {
            let before = Set(previous.items)
            let after = Set(state.items)
            let added = state.items.filter { !before.contains($0) }.count
            let removed = previous.items.filter { !after.contains($0) }.count
            if added > 0 { LabeledContent("Added Here", value: OperationText.songs(added)) }
            if removed > 0 { LabeledContent("Removed Here", value: OperationText.songs(removed)) }
            if previous.name != state.name { LabeledContent("Renamed From", value: previous.name) }
        }
    }

    @ViewBuilder private func song(_ id: String) -> some View {
        let isHere = currentIDs.contains(id)
        let row = HistorySongRow(item: items[id], fallbackTitle: "Unknown Song",
                                 detail: isCurrent || isHere ? nil : "Not in playlist now",
                                 available: available.contains(id))
        if !isCurrent, !isHere, let item = items[id], let playlistID = header?.playlistID,
           playlists.playlistNames[playlistID.uuidString] != nil {
            row.contextMenu {
                Button("Add Back to Playlist", icon: "text.badge.plus") {
                    store.add([item], to: playlistID)
                }
            }
            .iconSwipeAction("Add Back", icon: "text.badge.plus", edge: .leading, tint: .green) {
                store.add([item], to: playlistID)
            }
        } else {
            row
        }
    }

    private func load() async {
        let rebuilt = await history.rebuild(revisionID)
        guard case .state(let loaded) = rebuilt else {
            failed = true
            return
        }
        state = loaded
        if let parent = header?.parent, case .state(let older) = await history.rebuild(parent) { previous = older }
        let found = await history.items(loaded.items)
        items = found
        let values = Array(found.values)
        available = await Work.background(.utility) { Set(values.filter(HistoryStore.isAvailable).map(\.id)) }
    }

    private func play(_ state: PlaylistState) {
        let queue = state.items.compactMap { items[$0] }.filter { available.contains($0.id) }
        StartPlayback.album(queue, shuffled: false)
    }

    private func restore() {
        Task { outcome = await history.restore(revisionID, label: label) }
    }
}
