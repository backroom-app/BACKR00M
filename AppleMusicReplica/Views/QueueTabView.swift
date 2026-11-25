import SwiftUI

struct QueueTabView: View {
    @ObservedObject private var downloader = OfflineDownloadManager.shared
    @State private var pending: [OfflineDownloadManager.PendingBatch] = []

    private var state: LibraryState { LibraryState.shared }
    private var activity: ActivityFeed { ActivityFeed.shared }

    var body: some View {
        NavigationStack {
            List {
                downloadsSection
                nowSection
                recentSection
                cachesSection
                librarySection
            }
            .listBoxGap()
            .navigationTitle("Queue")
        }
        .tint(nil)
        .onAppear { ActivityFeed.shared.watch() }
        .onDisappear { ActivityFeed.shared.unwatch() }
        .task(id: state.downloadBatches) {
            pending = await Work.background {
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

    private var nowSection: some View {
        Section("Now") {
            if activity.running.isEmpty {
                Text("Nothing running")
                    .foregroundStyle(.secondary)
            }
            ForEach(activity.running) { row in
                QueueRow(title: row.title, detail: row.detail) {
                    HStack(spacing: 4) {
                        if row.count > 1 { Text("×\(row.count)") }
                        Text(row.time, style: .timer)
                    }
                    .monospacedDigit()
                }
            }
        }
    }

    @ViewBuilder
    private var recentSection: some View {
        if !activity.recent.isEmpty {
            Section("Recent") {
                ForEach(activity.recent) { row in
                    QueueRow(title: row.title, detail: row.detail) {
                        HStack(spacing: 4) {
                            if row.count > 1 { Text("×\(row.count)") }
                            Text(row.time, format: .dateTime.hour().minute().second())
                        }
                        .monospacedDigit()
                    }
                }
            }
        }
    }

    private var cachesSection: some View {
        Section("Caches") {
            ForEach(activity.caches) { cache in
                QueueRow(title: cache.name, detail: "\(cache.entries) in memory") {
                    Text("\(cache.hits) hits, \(cache.misses) misses")
                        .monospacedDigit()
                }
            }
        }
    }

    private var librarySection: some View {
        Section("Library") {
            if let scan = activity.scan {
                QueueRow(title: scan.album.map { "Scanning \($0)" } ?? "Checking the library folder",
                         detail: scan.total > 0 ? "\(scan.done) of \(scan.total) songs" : nil) {
                    ProgressView()
                }
            } else {
                QueueRow(title: "Library up to date",
                         detail: activity.scanFinished.map { "Checked \($0.formatted(date: .omitted, time: .shortened))" }) {
                    Image(systemName: "checkmark")
                }
            }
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
