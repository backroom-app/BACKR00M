import AVFoundation
import SwiftUI

struct ArchiveView: View {
    private let state = LibraryState.shared
    @State private var files: [LibraryScanner.ArchivedAudioFile] = []
    @State private var tags: [String: MediaItem] = [:]
    @State private var selection: Set<String> = []
    @State private var editMode: EditMode = .inactive
    @State private var confirmDelete: Set<String>?
    @State private var confirmDeleteAll = false

    var body: some View {
        Group {
            if files.isEmpty {
                ContentUnavailableView("No deleted songs", icon: "trash",
                    description: Text("Songs you delete wait here until you recover them or delete them permanently."))
            } else {
                deleteAllFloating(List(selection: $selection) {
                    Section {
                        ForEach(Array(files.enumerated()), id: \.element.id) { index, file in
                            row(file, place: .of(index, count: files.count))
                                .deleteSwipeAction { confirmDelete = [file.id] }
                                .iconSwipeAction("Recover", icon: "arrow.uturn.backward", edge: .leading,
                                                 tint: ModSettings.accent) { putBack([file.id]) }
                        }
                    } footer: {
                        Text("Swipe right to recover a song to your library, swipe left to delete it permanently. Tap Edit to pick several.")
                    }
                }
                .listBoxGap()
                .environment(\.editMode, $editMode))
            }
        }
        .navigationTitle("Deleted Songs")
        .navigationBarTitleDisplayMode(.inline)
        .hidesToolbarBackground()
        .toolbar {
            if !files.isEmpty {
                ToolbarItem(placement: .topBarTrailing) {
                    EditButton()
                        .environment(\.editMode, $editMode)
                }
            }
            if editMode.isEditing {
                ToolbarItemGroup(placement: .bottomBar) {
                    Button("Recover") { putBack(selection) }
                        .disabled(selection.isEmpty)
                    Spacer()
                    Button("Delete", role: .destructive) { confirmDelete = selection }
                        .disabled(selection.isEmpty)
                }
            }
        }
        .task { reload() }
        .alert("Delete permanently?", isPresented: Binding(
            get: { confirmDelete != nil },
            set: { if !$0 { confirmDelete = nil } }
        )) {
            Button("Delete", role: .destructive) {
                if let ids = confirmDelete { delete(ids) }
                confirmDelete = nil
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("\(confirmDelete?.count ?? 0) song\(confirmDelete?.count == 1 ? "" : "s") will be removed from this device. This can't be undone.")
        }
        .alert("Delete all permanently?", isPresented: $confirmDeleteAll) {
            Button("Delete All", role: .destructive) {
                try? LibraryScanner.emptyArchive()
                reload()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("All \(files.count) deleted song\(files.count == 1 ? "" : "s") will be removed from this device. This can't be undone.")
        }
    }

    @ViewBuilder
    private func deleteAllFloating<Content: View>(_ content: Content) -> some View {
        if editMode.isEditing {
            content
        } else {
            content.floatingUniversalButton("Delete All Permanently", role: .destructive) {
                confirmDeleteAll = true
            }
        }
    }

    private func row(_ file: LibraryScanner.ArchivedAudioFile, place: BoxRowPlace) -> some View {
        let info = tags[file.id]
        return SettingsSongRow(
            artwork: info?.artworkURL,
            title: info?.title ?? file.url.deletingPathExtension().lastPathComponent,
            subtitle: [info?.artistName, ByteCountFormatter.string(fromByteCount: file.byteSize, countStyle: .file)]
                .compactMap { $0 }.joined(separator: " · ")
        )
        .tag(file.id)
        .task(id: file.id) {
            if tags[file.id] == nil {
                tags[file.id] = await archivedTrack(file)
            }
        }
    }

    private func archivedTrack(_ file: LibraryScanner.ArchivedAudioFile) async -> MediaItem? {
        let stem = file.url.deletingPathExtension().lastPathComponent
        var item = LibraryScanner.archivedInfo(for: file.url)
        if item == nil { item = try? await LibraryScanner.track(for: file.url, fallbackTitle: stem) }
        guard var item else { return nil }
        if item.artworkURL.map({ !FileManager.default.fileExists(atPath: $0.path) }) ?? true {
            item.artworkURL = libraryArtwork(for: item, stem: stem)
        }
        return item
    }

    private var libraryAlbums: [LocalAlbum] { state.albumIDs.compactMap(state.album) }

    private func libraryArtwork(for item: MediaItem, stem: String) -> URL? {
        if let key = ArtworkStore.albumKey(for: item),
           let art = libraryAlbums.first(where: { album in
               album.tracks.contains { ArtworkStore.albumKey(for: $0) == key }
           })?.artworkURL {
            return art
        }
        return libraryAlbums.first { album in
            album.tracks.contains {
                ArchiveTitle.isSameSong(libraryTitle: $0.title, libraryArtist: $0.artistName, fileStem: stem,
                                        savedTitle: item.title, savedArtist: item.artistName)
            }
        }?.artworkURL
    }

    private func reload() {
        files = LibraryScanner.listArchivedFiles()
        selection = selection.filter { id in files.contains { $0.id == id } }
        if files.isEmpty { editMode = .inactive }
    }

    private func putBack(_ ids: Set<String>) {
        for file in files where ids.contains(file.id) {
            _ = try? LibraryScanner.restoreArchivedFile(file.url)
        }
        selection.subtract(ids)
        reload()
        Task { await MediaLibrary.shared.refresh(forceScan: true) }
    }

    private func delete(_ ids: Set<String>) {
        for file in files where ids.contains(file.id) {
            try? LibraryScanner.deleteArchivedFile(file.url)
        }
        selection.subtract(ids)
        reload()
    }
}
