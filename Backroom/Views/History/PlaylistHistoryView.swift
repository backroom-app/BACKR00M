import SwiftUI

struct PlaylistHistoryView: View {
    let playlistID: UUID
    private let history = HistoryStore.shared
    @State private var naming = false
    @State private var draftName = ""
    @State private var renaming: NamedSnapshot?
    @State private var confirmErase = false
    @State private var versionsLoaded = false
    @Environment(\.dismiss) private var dismiss

    private var revisions: [RevisionHeader] { history.ledger.revisions(of: playlistID) }
    private var snapshots: [NamedSnapshot] { history.ledger.snapshots(of: playlistID) }
    private var name: String {
        revisions.first { !$0.isDeleted }?.name ?? history.ledger.lastLive(of: playlistID)?.name ?? "Playlist"
    }
    private var isDeleted: Bool { revisions.first?.isDeleted == true }

    var body: some View {
        List {
            if !snapshots.isEmpty {
                Section("Named Versions") {
                    ForEach(Array(snapshots.enumerated()), id: \.element.id) { offset, snapshot in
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
                        .pictureBoxRow(.versionRow, .of(offset, count: snapshots.count))
                    }
                }
            }
            Section(isDeleted ? "Versions Before It Was Deleted" : "Versions") {
                ForEach(Array(revisions.enumerated()), id: \.element.id) { offset, revision in
                    Group {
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
                    .pictureBoxRow(.versionRow, .of(offset, count: revisions.count, more: !versionsLoaded))
                }
                if !versionsLoaded, !revisions.isEmpty {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                        .pictureBoxRow(.versionRow, .last)
                }
            }
        }
        .listStyle(.insetGrouped)
        .listBoxGap()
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
                        Button("Name This Version…", menuIcon: "tag") {
                            draftName = ""
                            naming = true
                        }
                    }
                    Button("Erase This Playlist's History…", menuIcon: "trash", role: .destructive) { confirmErase = true }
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
        .task(id: history.revision) {
            await history.loadVersions(of: playlistID)
            versionsLoaded = true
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
    static let side: CGFloat = PictureCardLook.versionRow.side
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
        HStack(spacing: PictureCardLook.versionRow.spacing) {
            Image(icon: icon)
                .font(PictureCardLook.versionRow.detail)
                .foregroundStyle(tone ?? Color.white)
                .frame(width: Self.side, height: Self.side)
                .background(RoundedRectangle(cornerRadius: Picture.corner(Self.side, .card), style: .continuous).fill((tone ?? Color(uiColor: .systemGray3)).opacity(tone == nil ? 1 : 0.22)))
            VStack(alignment: .leading, spacing: PictureCardLook.versionRow.textGap) {
                Text(title)
                    .font(PictureCardLook.versionRow.title)
                    .fontWeight(current ? .semibold : .regular)
                    .foregroundStyle(dimmed ? Color.secondary : Color.primary)
                    .lineLimit(1)
                Text(line)
                    .font(PictureCardLook.versionRow.subtitle)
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
                songSection("Songs in This Version", lines: state.items.map(versionLine), preview: Self.preview,
                            expanded: $showAll, note: state.items.isEmpty ? "This version has no songs." : nil)
            }
        }
        .listStyle(.insetGrouped)
        .listBoxGap()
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
                        Button("Play This Version", menuIcon: "play.fill") { play(state) }
                            .disabled(available.isEmpty)
                        if label == nil {
                            Button("Name This Version…", menuIcon: "tag") {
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
            Text(outcome?.message.text ?? "")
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
                songSection("Comes Back", lines: comparison.comesBack.map { HistorySongLine(id: $0) },
                            preview: Self.comparePreview, expanded: $showAllBack, mark: .added("Comes Back"))
                songSection("Goes Away", lines: comparison.leaves.map { HistorySongLine(id: $0) },
                            preview: Self.comparePreview, expanded: $showAllLeaving, mark: .removed("Goes Away"))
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

    private func songSection(_ title: String, lines: [HistorySongLine], preview: Int, expanded: Binding<Bool>,
                             mark: HistorySongMark? = nil, note: String? = nil) -> some View {
        HistorySongSection(title: title, lines: lines, preview: preview, expanded: expanded, mark: mark, note: note,
                           item: { items[$0] }, isAvailable: { available.contains($0) }, action: addBack)
    }

    private func versionLine(_ id: String) -> HistorySongLine {
        HistorySongLine(id: id, detail: comingBack.contains(id) && !isCurrent ? "Not in playlist now" : nil)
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

    private func addBack(_ id: String) -> HistorySongAction? {
        guard comingBack.contains(id), !isCurrent, let item = items[id], let playlistID = header?.playlistID,
              playlistExists else { return nil }
        let store = store
        return HistorySongAction(title: "Add Back to Playlist", short: "Add Back", icon: "text.badge.plus",
                                 tone: Palette.success) { store.add([item], to: playlistID) }
    }

    private func load() async {
        guard let found = await history.findHeader(revisionID),
              case .state(let loaded) = await history.rebuild(revisionID) else {
            failed = true
            return
        }
        state = loaded
        if let parent = found.parent, case .state(let older) = await history.rebuild(parent, near: found.parentChunk) {
            previous = older
            let kind = await history.findOperation(found.operation, near: found.chunk)?.kind ?? .edit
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
