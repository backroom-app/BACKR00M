import AVFoundation
import SwiftUI

struct ArchiveView: View {
    private let state = LibraryState.shared
    @State private var files: [ArchivedSong] = []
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
                                .songSwipeActions(add: SongSwipeAdd(title: "Recover", icon: "arrow.uturn.backward",
                                                                     tint: ModSettings.accent,
                                                                     perform: { putBack([file.id]) }),
                                                  delete: { confirmDelete = [file.id] })
                        }
                    } footer: {
                        Text("Swipe left to recover a song to your library, swipe right to delete it permanently. Tap Edit to pick several.")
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
        .task { await reload() }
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
                state.apply(.archiveEmptied)
                Task { await reload() }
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

    private func row(_ file: ArchivedSong, place: BoxRowPlace) -> some View {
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
                tags[file.id] = await state.archivedSong(file)
            }
        }
    }

    private func reload() async {
        files = await state.archivedFiles()
        selection = selection.filter { id in files.contains { $0.id == id } }
        if files.isEmpty { editMode = .inactive }
    }

    private func putBack(_ ids: Set<String>) {
        state.apply(.archiveRestored(files.filter { ids.contains($0.id) }.map(\.url)))
        selection.subtract(ids)
        Task { await reload() }
    }

    private func delete(_ ids: Set<String>) {
        state.apply(.archiveDeleted(files.filter { ids.contains($0.id) }.map(\.url)))
        selection.subtract(ids)
        Task { await reload() }
    }
}
