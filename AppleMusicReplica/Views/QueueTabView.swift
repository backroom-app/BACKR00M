import SwiftUI

struct QueueTabView: View {
    @ObservedObject private var downloader = OfflineDownloadManager.shared
    @ObservedObject private var library = MediaLibrary.shared
    @State private var pending: [OfflineDownloadManager.PendingBatch] = []

    private var state: LibraryState { LibraryState.shared }
    private var activity: WorkActivity { WorkActivity.shared }

    var body: some View {
        NavigationStack {
            List {
                downloadsSection
                workingSection
                finishedSection
                librarySection
            }
            .listBoxGap()
            .navigationTitle("Queue")
        }
        .tint(nil)
        .onAppear { WorkActivity.shared.watch() }
        .onDisappear { WorkActivity.shared.unwatch() }
        .task(id: state.downloadBatches) {
            pending = await Work.background(label: "Reading waiting downloads") {
                OfflineDownloadManager.pendingBatches()
            }
        }
    }

    private var downloadRows: [(id: String, progress: OfflineDownloadManager.JobProgress)] {
        let rows = state.downloads
            .map { (id: $0.key, progress: $0.value, rank: rank($0.value), title: title($0.key)) }
            .sorted { ($0.rank, $0.title) < ($1.rank, $1.title) }
        let open = rows.filter { $0.rank < 2 }
        let done = rows.filter { $0.rank == 2 }.prefix(Self.finishedDownloadsShown)
        return (open + done).map { (id: $0.id, progress: $0.progress) }
    }

    private static let finishedDownloadsShown = 20

    private func rank(_ progress: OfflineDownloadManager.JobProgress) -> Int {
        if progress.error != nil { return 1 }
        return progress.isCompleted ? 2 : 0
    }

    private func title(_ songID: String) -> String {
        state.song(songID)?.title ?? "Song"
    }

    @ViewBuilder
    private var downloadsSection: some View {
        let rows = downloadRows
        if downloader.activeBatchStatus != nil || !pending.isEmpty || !rows.isEmpty {
            Section("Downloads") {
                if let status = downloader.activeBatchStatus {
                    Text(status)
                }
                ForEach(pending, id: \.id) { batch in
                    QueueRow(title: batch.label,
                             detail: batch.automatic == true ? "Auto download, waiting" : "Waiting") {
                        Text("\(batch.items.count) songs")
                    }
                }
                ForEach(rows, id: \.id) { row in
                    QueueRow(title: title(row.id), detail: state.song(row.id)?.artistName) {
                        DownloadProgressMark(progress: row.progress)
                    }
                }
            }
        }
    }

    private var workingSection: some View {
        Section("Working Now") {
            if activity.running.isEmpty && activity.diskWaiting == 0 {
                Text("Nothing running")
                    .foregroundStyle(.secondary)
            }
            ForEach(activity.running) { job in
                QueueRow(title: job.label, detail: job.kind.name) {
                    Text(job.started, style: .timer)
                        .monospacedDigit()
                }
            }
            if activity.diskWaiting > 0 {
                LabeledContent("Waiting to save", value: "\(activity.diskWaiting)")
            }
        }
    }

    @ViewBuilder
    private var finishedSection: some View {
        if !activity.finished.isEmpty {
            Section("Recently Finished") {
                ForEach(activity.finished) { job in
                    QueueRow(title: job.label, detail: job.isSlow ? "\(job.kind.name), slow" : job.kind.name) {
                        HStack(spacing: 4) {
                            if job.isSlow { Image(systemName: "tortoise") }
                            Text("\(job.milliseconds ?? 0) ms")
                                .monospacedDigit()
                        }
                    }
                }
            }
        }
    }

    private var librarySection: some View {
        Section("Library") {
            LabeledContent("Scanning", value: library.isScanning ? "Yes" : "No")
            LabeledContent("Albums", value: "\(state.albumIDs.count)")
            LabeledContent("Songs", value: "\(state.songs.count)")
            LabeledContent("Favorites", value: "\(state.favorites.count)")
            LabeledContent("Playlists", value: "\(state.playlistIDs.count)")
            LabeledContent("Up Next", value: "\(state.queue.count)")
        }
    }
}

private struct QueueRow<Trailing: View>: View {
    let title: String
    let detail: String?
    @ViewBuilder let trailing: Trailing

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .lineLimit(1)
                if let detail {
                    Text(detail)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            Spacer()
            trailing
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }
}

private struct DownloadProgressMark: View {
    let progress: OfflineDownloadManager.JobProgress

    var body: some View {
        if progress.error != nil {
            Text("Failed")
        } else if progress.isCompleted {
            Image(systemName: "checkmark")
        } else {
            ProgressView(value: progress.progress)
                .tint(.white)
                .frame(width: 60)
        }
    }
}

private extension WorkKind {
    var name: String {
        switch self {
        case .background: return "Background"
        case .later: return "Later"
        case .disk: return "Disk"
        }
    }
}
