import SwiftUI

// MARK: - Archive manager (pushed, not inline)

/// Archived songs, out of the main Settings screen: restore or delete
/// individual files, or empty the whole archive. Reloads on open so it
/// always reflects what's on disk.
struct ArchiveView: View {
    @ObservedObject private var library = MediaLibrary.shared
    @State private var archivedFiles: [LibraryScanner.ArchivedAudioFile] = []
    @State private var confirmEmptyArchive = false

    var body: some View {
        Group {
            if archivedFiles.isEmpty {
                ContentUnavailableView("No archived songs", systemImage: "archivebox",
                    description: Text("Deleted songs land here until the archive is cleared."))
            } else {
                List {
                    ForEach(archivedFiles) { file in
                        HStack(spacing: 10) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(file.filename)
                                    .foregroundStyle(.white)
                                    .lineLimit(1)
                                Text(ByteCountFormatter.string(fromByteCount: file.byteSize, countStyle: .file))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Button {
                                if (try? LibraryScanner.restoreArchivedFile(file.url)) != nil {
                                    archivedFiles = LibraryScanner.listArchivedFiles()
                                    Task { await library.refresh(forceScan: true) }
                                }
                            } label: {
                                Image(systemName: "arrow.uturn.backward.circle")
                                    .font(.system(size: 18))
                                    .foregroundStyle(Palette.pillIcon)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Restore \(file.filename)")

                            Button(role: .destructive) {
                                try? LibraryScanner.deleteArchivedFile(file.url)
                                archivedFiles = LibraryScanner.listArchivedFiles()
                            } label: {
                                Image(systemName: "trash")
                                    .font(.system(size: 16))
                                    .foregroundStyle(.red)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Delete \(file.filename) permanently")
                        }
                    }
                    Section {
                        Button("Empty Archive (\(archivedFiles.count) file\(archivedFiles.count == 1 ? "" : "s"))",
                               role: .destructive) {
                            confirmEmptyArchive = true
                        }
                    }
                }
            }
        }
        .navigationTitle("Archived Songs")
        .navigationBarTitleDisplayMode(.inline)
        .usesToolbarBackgroundSetting()
        .task { archivedFiles = LibraryScanner.listArchivedFiles() }
        .alert("Are you sure?", isPresented: $confirmEmptyArchive) {
            Button("Delete Permanently", role: .destructive) {
                try? LibraryScanner.emptyArchive()
                archivedFiles = LibraryScanner.listArchivedFiles()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Permanently deletes all \(archivedFiles.count) archived audio file(s) from disk.")
        }
    }
}
