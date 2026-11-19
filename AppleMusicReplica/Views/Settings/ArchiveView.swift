import AVFoundation
import SwiftUI

struct ArchiveView: View {
    @ObservedObject private var library = MediaLibrary.shared
    @State private var files: [LibraryScanner.ArchivedAudioFile] = []
    @State private var tags: [String: ArchivedTags] = [:]
    @State private var selection: Set<String> = []
    @State private var editMode: EditMode = .inactive
    @State private var confirmDelete: Set<String>?
    @State private var confirmDeleteAll = false

    var body: some View {
        Group {
            if files.isEmpty {
                ContentUnavailableView("No deleted songs", systemImage: "trash",
                    description: Text("Songs you delete wait here until you put them back or delete them permanently."))
            } else {
                List(selection: $selection) {
                    Section {
                        ForEach(files) { file in
                            row(file)
                                .swipeActions(edge: .trailing) {
                                    Button(role: .destructive) { confirmDelete = [file.id] } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                                .swipeActions(edge: .leading) {
                                    Button { putBack([file.id]) } label: {
                                        Label("Put Back", systemImage: "arrow.uturn.backward")
                                    }
                                    .tint(ModSettings.accent)
                                }
                        }
                    } footer: {
                        Text("Swipe right to put a song back in your library, swipe left to delete it permanently. Tap Edit to pick several.")
                    }
                    if !editMode.isEditing {
                        Section {
                            Button("Delete All Permanently", role: .destructive) {
                                confirmDeleteAll = true
                            }
                        }
                    }
                }
                .environment(\.editMode, $editMode)
            }
        }
        .navigationTitle("Deleted Songs")
        .navigationBarTitleDisplayMode(.inline)
        .usesToolbarBackgroundSetting()
        .toolbar {
            if !files.isEmpty {
                ToolbarItem(placement: .topBarTrailing) {
                    EditButton()
                        .environment(\.editMode, $editMode)
                }
            }
            if editMode.isEditing {
                ToolbarItemGroup(placement: .bottomBar) {
                    Button("Put Back") { putBack(selection) }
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

    private func row(_ file: LibraryScanner.ArchivedAudioFile) -> some View {
        let info = tags[file.id]
        return HStack(spacing: 12) {
            ArtworkView(url: info?.artworkURL, size: 44)
            VStack(alignment: .leading, spacing: 2) {
                Text(info?.title ?? file.url.deletingPathExtension().lastPathComponent)
                    .foregroundStyle(.white)
                    .lineLimit(1)
                Text([info?.artist, ByteCountFormatter.string(fromByteCount: file.byteSize, countStyle: .file)]
                    .compactMap { $0 }.joined(separator: " · "))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
        .tag(file.id)
        .task(id: file.id) {
            if tags[file.id] == nil {
                tags[file.id] = await ArchivedTags.load(file.url)
            }
        }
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
        Task { await library.refresh(forceScan: true) }
    }

    private func delete(_ ids: Set<String>) {
        for file in files where ids.contains(file.id) {
            try? LibraryScanner.deleteArchivedFile(file.url)
        }
        selection.subtract(ids)
        reload()
    }
}

struct ArchivedTags {
    var title: String?
    var artist: String?
    var artworkURL: URL?

    static func load(_ url: URL) async -> ArchivedTags {
        var result = ArchivedTags()
        guard let items = try? await AVURLAsset(url: url).load(.commonMetadata) else { return result }
        for item in items {
            switch item.commonKey {
            case .commonKeyTitle?: result.title = try? await item.load(.stringValue)
            case .commonKeyArtist?: result.artist = try? await item.load(.stringValue)
            case .commonKeyArtwork?:
                if let data = try? await item.load(.dataValue) {
                    let folder = FileManager.default.temporaryDirectory.appendingPathComponent("DeletedSongArt", isDirectory: true)
                    try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
                    let file = folder.appendingPathComponent(String(url.path.hashValue, radix: 36) + ".img")
                    if (try? data.write(to: file)) != nil { result.artworkURL = file }
                }
            default: break
            }
        }
        return result
    }
}
