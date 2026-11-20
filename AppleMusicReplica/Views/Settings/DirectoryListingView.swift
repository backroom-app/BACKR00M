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
                Section {
                    HStack(spacing: 12) {
                        Button {
                            playDirectory(shuffled: false)
                        } label: {
                            Label("Play Folder", systemImage: "play.fill")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(Palette.pillIcon)
                        }
                        Spacer()
                        Button {
                            playDirectory(shuffled: true)
                        } label: {
                            Label("Shuffle", systemImage: "shuffle")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(Palette.pillIcon)
                        }
                    }
                }
            }

            if !subdirectories.isEmpty {
                Section("Folders") {
                    ForEach(subdirectories, id: \.path) { folderURL in
                        NavigationLink {
                            DirectoryListingView(directoryURL: folderURL, isRoot: false)
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "folder.fill")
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
                        Button {
                            playFile(at: index)
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "music.note")
                                    .foregroundStyle(.secondary)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(track(for: fileURL).title)
                                        .foregroundStyle(.white)
                                        .lineLimit(1)
                                    Text(fileURL.lastPathComponent)
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(1)
                                }
                            }
                        }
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
        .navigationTitle(isRoot ? "Music Folder" : directoryURL.lastPathComponent)
        .navigationBarTitleDisplayMode(.inline)
        .usesToolbarBackgroundSetting()
        .onAppear { loadDirectory() }
    }

    private func loadDirectory() {
        let fm = FileManager.default
        guard let urls = try? fm.contentsOfDirectory(
            at: directoryURL,
            includingPropertiesForKeys: [.isDirectoryKey],
            options: [.skipsHiddenFiles]
        ) else { return }

        let systemSkip: Set<String> = ["artwork", "archive", "lyrics", "flight", "snapshots"]
        var dirs: [URL] = []
        var files: [URL] = []
        for url in urls {
            let isDir = (try? url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) ?? false
            if isDir {
                if isRoot && systemSkip.contains(url.lastPathComponent.lowercased()) { continue }
                dirs.append(url)
            } else if LibraryScanner.supportedExtensions.contains(url.pathExtension.lowercased()) {
                files.append(url)
            }
        }
        subdirectories = dirs.sorted { $0.lastPathComponent.localizedCaseInsensitiveCompare($1.lastPathComponent) == .orderedAscending }
        audioFiles = files.sorted { $0.lastPathComponent.localizedCaseInsensitiveCompare($1.lastPathComponent) == .orderedAscending }
    }

    private func track(for fileURL: URL) -> MediaItem {
        let entries = DatabaseStore.loadEntries()
        if let cached = entries[fileURL.path]?.item {
            return cached
        }
        return MediaItem(
            id: "local.\(fileURL.path)",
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
        guard !queue.isEmpty else { return }
        let player = MusicBackend.shared.player
        if shuffled && !player.isShuffled { player.toggleShuffle() }
        let first = shuffled ? Int.random(in: 0..<queue.count) : 0
        Task { try? await player.play(queue[first], queue: queue) }
    }

    private func playFile(at index: Int) {
        let queue = audioFiles.map { track(for: $0) }
        guard queue.indices.contains(index) else { return }
        Task { try? await MusicBackend.shared.player.play(queue[index], queue: queue) }
    }
}
