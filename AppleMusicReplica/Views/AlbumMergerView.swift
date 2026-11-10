import SwiftUI

// MARK: - B2: Album Merger (pushed view + sheet wrapper)

/// The merger Form without any NavigationStack, so Settings can push it
/// (swipe-back) while the album screen keeps presenting it as a sheet.
struct AlbumMergerView: View {
    var sourceAlbum: LocalAlbum? = nil
    var showsCancelButton = false
    var dismissAfterMerge = false
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var library = MediaLibrary.shared

    @State private var selectedAlbumIDs: Set<String> = []
    @State private var targetTitle: String = ""
    @State private var targetArtist: String = ""
    /// One-tap suggested merge, set by the row button, confirmed by the
    /// alert below (same "Are you sure?" shape as the archive/artwork
    /// confirmations).
    @State private var suggestedMerge: [LocalAlbum]?
    /// Undo target, same confirm pattern. Reloaded on open + after every
    /// merge/unmerge so the list never lies.
    @State private var mergeRecords: [DatabaseStore.MergeRecord] = []
    @State private var unmergingRecord: DatabaseStore.MergeRecord?

    /// Fuzzy groups from the same title-fold the Settings row counts.
    private var suggestions: [[LocalAlbum]] {
        AlbumMergeSuggestions.suggestionGroups(in: library.albums)
    }

    var body: some View {
        Form {
                if !mergeRecords.isEmpty {
                    Section {
                        ForEach(mergeRecords) { record in
                            mergedRow(for: record)
                        }
                    } header: {
                        Text("Merged")
                    } footer: {
                        Text("Unmerge puts every song back under its original album. Songs you retagged after the merge keep the newer tags.")
                    }
                }
                if !suggestions.isEmpty {
                    Section {
                        ForEach(Array(suggestions.enumerated()), id: \.offset) { _, group in
                            suggestedRow(for: group)
                        }
                    } header: {
                        Text("Suggested")
                    } footer: {
                        Text("One tap merges the group under the first album's title and artist.")
                    }
                }
                Section("Select Albums to Merge") {
                    ForEach(library.albums) { album in
                        Button {
                            if selectedAlbumIDs.contains(album.id) {
                                selectedAlbumIDs.remove(album.id)
                            } else {
                                selectedAlbumIDs.insert(album.id)
                                if targetTitle.isEmpty {
                                    targetTitle = album.title
                                    targetArtist = album.artistName
                                }
                            }
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: selectedAlbumIDs.contains(album.id) ? "checkmark.circle.fill" : "circle")
                                    .foregroundStyle(selectedAlbumIDs.contains(album.id) ? Palette.pillIcon : .secondary)
                                ArtworkView(url: album.artworkURL, size: 42)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(album.title)
                                        .foregroundStyle(.white)
                                        .lineLimit(1)
                                    Text("\(album.artistName) · \(album.tracks.count) songs")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(1)
                                }
                            }
                        }
                    }
                }

                Section("Unified Album Identity") {
                    TextField("Merged Album Title", text: $targetTitle)
                    TextField("Merged Album Artist", text: $targetArtist)
                }
            }
            .navigationTitle("Merge Albums")
            .navigationBarTitleDisplayMode(.inline)
            .usesToolbarBackgroundSetting()
            .toolbar {
                if showsCancelButton {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { dismiss() }
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Merge") {
                        let chosen = library.albums.filter { selectedAlbumIDs.contains($0.id) }
                        DatabaseStore.mergeAlbums(chosen, intoTitle: targetTitle, albumArtist: targetArtist)
                        mergeRecords = DatabaseStore.loadMergeRecords()
                        Task {
                            await library.refresh()
                            if dismissAfterMerge { dismiss() }
                        }
                    }
                    .fontWeight(.semibold)
                    .disabled(selectedAlbumIDs.count < 2 || targetTitle.trimmingCharacters(in: .whitespaces).isEmpty || library.isScanning)
                }
            }
            .onAppear {
                if let sourceAlbum {
                    selectedAlbumIDs.insert(sourceAlbum.id)
                    targetTitle = sourceAlbum.title
                    targetArtist = sourceAlbum.artistName
                }
                mergeRecords = DatabaseStore.loadMergeRecords()
            }
            .alert("Are you sure?", isPresented: Binding(
                get: { suggestedMerge != nil },
                set: { if !$0 { suggestedMerge = nil } }
            )) {
                Button("Merge", role: .destructive) {
                    guard let group = suggestedMerge else { return }
                    suggestedMerge = nil
                    DatabaseStore.mergeAlbums(group,
                                              intoTitle: group[0].title,
                                              albumArtist: group[0].artistName)
                    mergeRecords = DatabaseStore.loadMergeRecords()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text(suggestedMergeMessage)
            }
            .alert("Unmerge?", isPresented: Binding(
                get: { unmergingRecord != nil },
                set: { if !$0 { unmergingRecord = nil } }
            )) {
                Button("Unmerge", role: .destructive) {
                    guard let record = unmergingRecord else { return }
                    unmergingRecord = nil
                    DatabaseStore.unmergeAlbums(recordID: record.id)
                    mergeRecords = DatabaseStore.loadMergeRecords()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text(unmergeMessage)
            }
        .preferredColorScheme(.dark)
    }

    /// One suggested fuzzy group row: titles + counts left, one-tap Merge
    /// right (the confirm alert does the rest). Split out so the Form body
    /// stays type-checkable.
    private func suggestedRow(for group: [LocalAlbum]) -> some View {
        let songTotal = group.reduce(0) { $0 + $1.tracks.count }
        return HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(group.map(\.title).joined(separator: " + "))
                    .foregroundStyle(.white)
                    // Long split-album names wrap to 5 lines, … on the 5th.
                    .lineLimit(5)
                    .truncationMode(.tail)
                Text("\(group.count) albums · \(songTotal) songs")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 4)
            Button("Merge") {
                suggestedMerge = group
            }
            .buttonStyle(.borderedProminent)
            .tint(ModSettings.themeRed)
            .controlSize(.small)
            // Refresh is still re-grouping after a merge — tapping again
            // in that window used to stack duplicate merges/records.
            .disabled(library.isScanning)
        }
    }

    /// One merged record row: what it became + where it came from, with a
    /// one-tap Unmerge on the right. Split out to keep the Form body cheap.
    private func mergedRow(for record: DatabaseStore.MergeRecord) -> some View {
        let origins = Set(record.members.map { $0.previousAlbumTitle ?? "Unknown album" })
        return HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(record.targetTitle)
                    .foregroundStyle(.white)
                    .lineLimit(5)
                    .truncationMode(.tail)
                Text("\(origins.count) album\(origins.count == 1 ? "" : "s") · \(record.members.count) songs")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 4)
            Button("Unmerge") {
                unmergingRecord = record
            }
            .buttonStyle(.bordered)
            .tint(ModSettings.themeRed)
            .controlSize(.small)
        }
    }

    private var unmergeMessage: String {
        guard let record = unmergingRecord else { return "" }
        return "Put \(record.members.count) songs back under their original albums? Files stay where they are — only the album grouping changes."
    }

    private var suggestedMergeMessage: String {
        guard let group = suggestedMerge else { return "" }
        return "Merge \(group.count) albums into \"\(group[0].title)\" by \(group[0].artistName)? This rewrites their album tags."
    }
}

/// Sheet wrapper for the album screen's "Merge Into Another Album…" menu:
/// NavigationStack + Cancel around the shared merger view.
struct AlbumMergerSheet: View {
    let sourceAlbum: LocalAlbum?

    var body: some View {
        NavigationStack {
            AlbumMergerView(sourceAlbum: sourceAlbum,
                             showsCancelButton: true,
                             dismissAfterMerge: true)
        }
        .preferredColorScheme(.dark)
    }
}
