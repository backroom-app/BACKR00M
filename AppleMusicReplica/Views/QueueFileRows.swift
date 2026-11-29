import SwiftUI

struct QueueFileRows: View {
    @ObservedObject private var library = MediaLibrary.shared
    @ObservedObject private var duplicates = DuplicateLibrary.shared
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
                    .usesToolbarBackgroundSetting()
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
                        detail: duplicates.groups.isEmpty ? "" : "\(duplicates.groups.count)")
            }
            NavigationLink { ArchiveView() } label: {
                linkRow("Deleted Songs", icon: "trash.fill", detail: archivedFiles.isEmpty ? "" : "\(archivedFiles.count)")
            }
            regenerateRows
        }
        .buttonStyle(.plain)
        .alert("Regenerate Database?", isPresented: $confirmRegenerate) {
            Button("Regenerate", role: .destructive) { regenerate() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Re-reads every audio file's tags from scratch and rebuilds Library Database.json. Albums already on screen stay visible while the background scan runs.")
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
        .task {
            if !library.isScanning {
                missingTracks = DatabaseStore.missingTracks()
            }
            archivedFiles = LibraryScanner.listArchivedFiles()
            artworkAlbums = ArtworkStore.artworkChoicesModel().filter { $0.hasChoices }
        }
        .onChange(of: library.isScanning) { _, scanning in
            if !scanning {
                missingTracks = DatabaseStore.missingTracks()
                archivedFiles = LibraryScanner.listArchivedFiles()
                artworkAlbums = ArtworkStore.artworkChoicesModel().filter { $0.hasChoices }
            }
        }
    }

    private func linkRow(_ title: String, icon: String, detail: String) -> some View {
        StatsRow(icon: icon, title: title) {
            HStack(spacing: 8) {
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
            StatsRow(icon: "arrow.clockwise", title: "Regenerate Database") {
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
                Image(systemName: "trash")
                    .font(.body)
                    .foregroundStyle(.red)
                    .frame(width: 40, height: 40)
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
