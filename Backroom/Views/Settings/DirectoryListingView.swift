import SwiftUI

// MARK: - B4: Folder Hierarchy Browser (pushed from Files & Organization)

struct DirectoryListingView: View {
    let directoryURL: URL
    let isRoot: Bool

    @State private var subdirectories: [URL] = []
    @State private var audioFiles: [URL] = []

    var body: some View {
        List {
            if !audioFiles.isEmpty {
                ListActionSection {
                    AlbumActionRow(hasThird: false,
                                   onPlay: { playDirectory(shuffled: false) },
                                   onShuffle: { playDirectory(shuffled: true) }) { EmptyView() }
                }
            }

            if !subdirectories.isEmpty {
                Section("Folders") {
                    ForEach(subdirectories, id: \.path) { folderURL in
                        NavigationLink {
                            DirectoryListingView(directoryURL: folderURL, isRoot: false)
                        } label: {
                            HStack(spacing: Design.Space.l) {
                                Image(icon: "folder.fill")
                                    .foregroundStyle(Palette.pillIcon)
                                Text(folderURL.lastPathComponent)
                                    .foregroundStyle(.white)
                                    .lineLimit(1)
                            }
                        }
                    }
                }
            }

            if !audioFiles.isEmpty {
                Section("Audio Files (\(audioFiles.count))") {
                    ForEach(Array(audioFiles.enumerated()), id: \.element.path) { index, fileURL in
                        let item = track(for: fileURL)
                        Button {
                            playFile(at: index)
                        } label: {
                            SettingsSongRow(artwork: item.artworkURL, title: item.title, subtitle: fileURL.lastPathComponent, place: nil)
                        }
                        .pictureBoxRow(.settingsRow, .of(index, count: audioFiles.count), trailing: Design.Page.side)
                    }
                }
            }

            if subdirectories.isEmpty && audioFiles.isEmpty {
                Section {
                    Text("No subfolders or audio files in this directory.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .listBoxGap()
        .navigationTitle(isRoot ? "Music Folder" : directoryURL.lastPathComponent)
        .navigationBarTitleDisplayMode(.inline)
        .hidesToolbarBackground()
        .onAppear { loadDirectory() }
    }

    private func loadDirectory() {
        guard let found = LibraryState.shared.folderContents(of: directoryURL, isRoot: isRoot) else { return }
        subdirectories = found.folders
        audioFiles = found.songFiles
    }

    private func track(for fileURL: URL) -> MediaItem {
        let id = DatabaseStore.localID(fileURL)
        if let song = LibraryState.shared.song(id) {
            return song
        }
        return MediaItem(
            id: id,
            title: fileURL.deletingPathExtension().lastPathComponent,
            artistName: directoryURL.lastPathComponent,
            albumTitle: directoryURL.lastPathComponent,
            albumArtistName: nil,
            duration: nil,
            artworkURL: nil,
            source: .localFile(fileURL: fileURL)
        )
    }

    private func playDirectory(shuffled: Bool) {
        let queue = audioFiles.map { track(for: $0) }
        StartPlayback.album(queue, shuffled: shuffled)
    }

    private func playFile(at index: Int) {
        let queue = audioFiles.map { track(for: $0) }
        guard queue.indices.contains(index) else { return }
        StartPlayback.song(queue[index], in: queue)
    }
}
