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
                    .listRowInsets(VersionRow.insets)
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
                .listRowInsets(VersionRow.insets)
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
                          line: [isCurrent ? action : when, OperationText.songs(revision.count)].joined(separator: " · "),
                          delta: before.map { revision.count - $0 } ?? revision.count,
                          current: isCurrent)
    }
}

struct VersionRow: View {
    static let side: CGFloat = 44
    static let inset: CGFloat = 8
    static let insets = EdgeInsets(top: inset, leading: inset, bottom: inset, trailing: 16)
    let icon: String
    let title: String
    let line: String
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
            Spacer(minLength: 0)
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
    @State private var change: PlaylistDiff?
    @State private var failed = false
    @State private var items: [String: MediaItem] = [:]
    @State private var available: Set<String> = []
    @State private var comparison: VersionComparison?
    @State private var comingBack: Set<String> = []
    @State private var outcome: HistoryStore.Outcome?
    @State private var naming = false
    @State private var draftName = ""
    @State private var showAll = false
    @State private var showAllBack = false
    @State private var showAllLeaving = false

    private static let preview = 50
    private static let comparePreview = 8

    private struct CompareKey: Equatable {
        let version: PlaylistState?
        let now: PlaylistState?
    }

    private var header: RevisionHeader? { history.ledger.header(revisionID) }
    private var isCurrent: Bool { history.ledger.head(of: header?.playlistID ?? UUID())?.id == revisionID }
    private var playlistExists: Bool {
        header.map { playlists.playlistNames[$0.playlistID.uuidString] != nil } ?? false
    }
    private var nowState: PlaylistState? {
        guard let key = header?.playlistID.uuidString, let name = playlists.playlistNames[key] else { return nil }
        return PlaylistState(name: name, items: playlists.playlists[key] ?? [])
    }

    var body: some View {
        List {
            if let state, let header {
                comparisonSections(state)
                Section("About This Version") {
                    LabeledContent("Saved", value: header.at.formatted(date: .abbreviated, time: .shortened))
                    LabeledContent("Songs", value: "\(state.items.count)")
                    if let label { LabeledContent("Name", value: label) }
                    let unavailable = state.items.count(where: { !available.contains($0) })
                    if unavailable > 0 { LabeledContent("Unavailable", value: OperationText.songs(unavailable)) }
                    changeLines
                }
                Section(state.items.isEmpty ? "No Songs" : "Songs in This Version") {
                    let shown = showAll ? state.items : Array(state.items.prefix(Self.preview))
                    ForEach(Array(shown.enumerated()), id: \.offset) { _, id in
                        song(id, comesBack: comingBack.contains(id))
                    }
                    .listRowInsets(VersionRow.insets)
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
            if let state {
                ToolbarItem(placement: .topBarTrailing) {
                    TopBarMenu(systemName: "ellipsis", label: "More") {
                        Button("Play This Version", icon: "play.fill") { play(state) }
                            .disabled(available.isEmpty)
                        if label == nil {
                            Button("Name This Version…", icon: "tag") {
                                draftName = ""
                                naming = true
                            }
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
        .task(id: CompareKey(version: state, now: nowState)) { await compare() }
    }

    @ViewBuilder private func comparisonSections(_ state: PlaylistState) -> some View {
        if isCurrent {
            Section("Compared with Now") {
                Label("This is your playlist as it is now.", icon: "checkmark.circle")
                    .foregroundStyle(.secondary)
            }
        } else if !playlistExists {
            Section("Compared with Now") {
                Label("This playlist was deleted. Restoring brings it back with these songs.", icon: "trash")
                    .foregroundStyle(.secondary)
            }
            restoreSection(effect: "You can undo it right after.")
        } else if let comparison {
            if comparison.isSame {
                Section("Compared with Now") {
                    Label("Same songs and order as your playlist now.", icon: "equal.circle")
                        .foregroundStyle(.secondary)
                }
            } else {
                compareList("Comes Back", comparison.comesBack, mark: "plus", tone: Palette.success,
                            expanded: $showAllBack, comesBack: true)
                compareList("Goes Away", comparison.leaves, mark: "minus", tone: Palette.removed,
                            expanded: $showAllLeaving, comesBack: false)
                if comparison.reordered || comparison.renamed {
                    Section("Also Changes") {
                        if comparison.reordered {
                            LabeledContent("Order", value: "Back to this order")
                        }
                        if comparison.renamed {
                            LabeledContent("Name", value: "“\(comparison.nameThen)”")
                        }
                    }
                }
                restoreSection(effect: comparison.effect + " You can undo it right after.")
            }
        } else {
            Section("Compared with Now") {
                ProgressView()
                    .frame(maxWidth: .infinity)
            }
        }
    }

    @ViewBuilder private func compareList(_ title: String, _ ids: [String], mark: String, tone: Color,
                                          expanded: Binding<Bool>, comesBack: Bool) -> some View {
        if !ids.isEmpty {
            Section("\(title) · \(ids.count)") {
                let shown = expanded.wrappedValue ? ids : Array(ids.prefix(Self.comparePreview))
                ForEach(shown, id: \.self) { id in
                    song(id, comesBack: comesBack, mark: CompareMark(icon: mark, tone: tone, hint: title))
                }
                .listRowInsets(VersionRow.insets)
                if ids.count > Self.comparePreview {
                    ShowAllButton(count: ids.count, expanded: expanded)
                        .frame(maxWidth: .infinity)
                }
            }
        }
    }

    private func restoreSection(effect: String) -> some View {
        ListActionSection {
            Button {
                restore()
            } label: {
                Label("Restore This Version", icon: "clock.arrow.circlepath")
            }
            .buttonStyle(.universal)
        } footer: {
            Text(effect)
        }
    }

    @ViewBuilder private var changeLines: some View {
        if let state, let previous, let change {
            if !change.added.isEmpty { LabeledContent("Added Here", value: OperationText.songs(change.added.count)) }
            if !change.removed.isEmpty { LabeledContent("Removed Here", value: OperationText.songs(change.removed.count)) }
            if previous.name != state.name { LabeledContent("Renamed From", value: previous.name) }
        }
    }

    private struct CompareMark {
        let icon: String
        let tone: Color
        let hint: String
    }

    @ViewBuilder private func song(_ id: String, comesBack: Bool, mark: CompareMark? = nil) -> some View {
        let row = HStack(spacing: 10) {
            if let mark {
                Image(icon: mark.icon)
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(mark.tone)
                    .frame(width: 16)
            }
            HistorySongRow(item: items[id], fallbackTitle: "Unknown Song",
                           detail: comesBack && mark == nil && !isCurrent ? "Not in playlist now" : nil,
                           available: available.contains(id))
        }
        .accessibilityElement(children: .combine)
        .accessibilityHint(mark?.hint ?? "")
        if comesBack, !isCurrent, let item = items[id], let playlistID = header?.playlistID, playlistExists {
            row.contextMenu {
                Button("Add Back to Playlist", icon: "text.badge.plus") {
                    store.add([item], to: playlistID)
                }
            }
            .iconSwipeAction("Add Back", icon: "text.badge.plus", edge: .leading, tint: Palette.success) {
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
        if let header, let parent = header.parent, case .state(let older) = await history.rebuild(parent) {
            previous = older
            let kind = history.ledger.operation(header.operation)?.kind ?? .edit
            change = await Work.background(.userInitiated) { PlaylistDiff(kind, before: older, after: loaded) }
        }
        await fill(loaded.items)
    }

    private func compare() async {
        guard let state, !isCurrent else {
            comparison = nil
            comingBack = []
            return
        }
        let now = nowState
        let result = await Work.background(.userInitiated) { VersionComparison(version: state, now: now) }
        guard !Task.isCancelled else { return }
        comparison = result
        comingBack = Set(result.comesBack)
        await fill(result.leaves)
    }

    private func fill(_ ids: [String]) async {
        let missing = ids.filter { items[$0] == nil }
        guard !missing.isEmpty else { return }
        let found = await history.items(missing)
        items.merge(found) { $1 }
        let values = Array(found.values)
        let ready = await Work.background(.utility) { Set(values.filter(HistoryStore.isAvailable).map(\.id)) }
        available.formUnion(ready)
    }

    private func play(_ state: PlaylistState) {
        let queue = state.items.compactMap { items[$0] }.filter { available.contains($0.id) }
        StartPlayback.album(queue, shuffled: false)
    }

    private func restore() {
        Task { outcome = await history.restore(revisionID, label: label) }
    }
}
