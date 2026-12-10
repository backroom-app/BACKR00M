import SwiftUI

private struct FileLists: Sendable {
    let missing: [MediaItem]?
    let archived: [LibraryScanner.ArchivedAudioFile]
    let artwork: [ArtworkStore.AlbumArtworkOptions]
}

struct QueueFileRows: View {
    @ObservedObject private var library = MediaLibrary.shared
    @ObservedObject private var duplicates = DuplicateLibrary.shared
    private let state = LibraryState.shared
    @State private var missingTracks: [MediaItem] = []
    @State private var archivedFiles: [LibraryScanner.ArchivedAudioFile] = []
    @State private var artworkAlbums: [ArtworkStore.AlbumArtworkOptions] = []
    @State private var confirmRegenerate = false
    @State private var databaseMessage: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            NavigationLink {
                DirectoryListingView(directoryURL: DatabaseStore.folder, isRoot: true)
                    .navigationTitle("Files")
                    .navigationBarTitleDisplayMode(.inline)
                    .hidesToolbarBackground()
            } label: {
                linkRow("Files", icon: "folder.fill", detail: "\(songCount) song\(songCount == 1 ? "" : "s")")
            }
            NavigationLink { ArtworkManagerView() } label: {
                linkRow("Album Artwork", icon: "photo.on.rectangle.angled",
                        detail: artworkAlbums.isEmpty ? "" : "\(artworkAlbums.count)")
            }
            if !mergeSuggestionGroups.isEmpty {
                NavigationLink {
                    AlbumMergerView()
                        .navigationTitle("Merge Albums")
                        .navigationBarTitleDisplayMode(.inline)
                } label: {
                    linkRow("Merge split albums…", icon: "arrow.triangle.merge",
                            detail: "\(mergeSuggestionGroups.count) potential")
                }
            }
            NavigationLink { DuplicatesView() } label: {
                linkRow("Duplicates", icon: "square.on.square",
                        detail: duplicates.found.isEmpty ? "" : "\(duplicates.found.count)")
            }
            NavigationLink { ArchiveView() } label: {
                linkRow("Deleted Songs", icon: "trash.fill", detail: archivedFiles.isEmpty ? "" : "\(archivedFiles.count)")
            }
            regenerateRows
        }
        .buttonStyle(.plain)
        .alert("Reload Library?", isPresented: $confirmRegenerate) {
            Button("Reload", role: .destructive) { regenerate() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Reads every song's details again from its file. Your albums fill back in as each file is read.")
        }
        .tint(.primary)
        .alert("Database", isPresented: Binding(
            get: { databaseMessage != nil },
            set: { if !$0 { databaseMessage = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(databaseMessage ?? "")
        }
        .task(id: state.refreshes) {
            let scanning = library.isScanning
            let read = await Work.background {
                FileLists(missing: scanning ? nil : DatabaseStore.missingTracks(),
                          archived: LibraryScanner.listArchivedFiles(),
                          artwork: ArtworkStore.artworkChoicesModel().filter { $0.hasChoices })
            }
            guard !Task.isCancelled else { return }
            if let missing = read.missing, !library.isScanning { missingTracks = missing }
            archivedFiles = read.archived
            artworkAlbums = read.artwork
        }
    }

    private func linkRow(_ title: String, icon: String, detail: String) -> some View {
        StatsRow(icon: icon, title: title) {
            HStack(spacing: Design.Space.m) {
                if !detail.isEmpty { Text(detail).monospacedDigit() }
                RowChevron()
            }
        }
    }

    @ViewBuilder
    private var regenerateRows: some View {
        Button {
            confirmRegenerate = true
        } label: {
            StatsRow(icon: "arrow.clockwise", title: "Reload Library") {
                if !missingTracks.isEmpty { Text("\(missingTracks.count) missing") }
            }
        }
        .disabled(library.isScanning)
        if library.isScanning {
            StatsRow(title: "Scanning files…", detail: "Reloading songs…")
        } else {
            ForEach(missingTracks) { song in
                missingRow(song)
            }
            if missingTracks.count > 1 {
                DestructiveButton("Remove all \(missingTracks.count) missing songs") {
                    deleteMissing(Set(missingTracks.map(\.id)))
                }
                .padding(.horizontal, StatsLook.gutter)
                .padding(.top, StatsLook.rowPadding)
            }
        }
    }

    private var songCount: Int {
        library.albums.reduce(0) { $0 + $1.tracks.count }
    }

    private var mergeSuggestionGroups: [[LocalAlbum]] {
        AlbumMergeSuggestions.suggestionGroups(in: library.albums)
    }

    private func missingRow(_ song: MediaItem) -> some View {
        StatsRow(title: song.title, detail: missingSubtitle(song)) {
            Button {
                deleteMissing([song.id])
            } label: {
                Image(icon: "trash")
                    .font(.body)
                    .foregroundStyle(.red)
                    .frame(width: Design.QueueTab.queueFileTrashSide, height: Design.QueueTab.queueFileTrashSide)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Remove \(song.title) from database")
        }
    }

    private func missingSubtitle(_ song: MediaItem) -> String {
        let file: String?
        if case .localFile(let url) = song.source {
            file = url.lastPathComponent
        } else {
            file = nil
        }
        let artist: String? = song.artistName.isEmpty ? nil : song.artistName
        return [file, artist].compactMap { $0 }.joined(separator: " — ")
    }

    private func deleteMissing(_ ids: Set<String>) {
        guard !ids.isEmpty else { return }
        DatabaseStore.deleteFromDatabase(itemIDs: ids)
        missingTracks = DatabaseStore.missingTracks()
    }

    private func regenerate() {
        DatabaseStore.regenerateDatabase()
        missingTracks = []
        Task {
            await library.refresh(forceScan: true)
            let count = library.albums.count
            let trackCount = library.albums.reduce(0) { $0 + $1.tracks.count }
            databaseMessage = "Database regenerated — \(count) album\(count == 1 ? "" : "s"), \(trackCount) track(s) rescanned."
        }
    }
}
