import SwiftUI

struct QueueTabView: View {
    @ObservedObject private var downloader = OfflineDownloadManager.shared
    @State private var pending: [OfflineDownloadManager.PendingBatch] = []
    @State private var storage: StorageBreakdown?
    @State private var measuredVersion: Int?

    private var state: LibraryState { LibraryState.shared }
    private var activity: ActivityFeed { ActivityFeed.shared }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: StatsLook.sectionSpacing) {
                    storageSection
                    QueueFileRows()
                    downloadsSection
                    nowSection
                    recentSection
                    cachesSection
                    librarySection
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, Design.Space.m)
                .padding(.bottom, Design.Page.barRoom)
            }
            .background(Color.black.ignoresSafeArea())
            .navigationTitle("Queue")
            .hidesToolbarBackground()
        }
        .tint(nil)
        .onAppear { ActivityFeed.shared.watch() }
        .onDisappear { ActivityFeed.shared.unwatch() }
        .task(id: state.downloadBatches) {
            pending = await Work.background {
                OfflineDownloadManager.pendingBatches()
            }
        }
        .task(id: state.contentVersion) {
            if storage == nil { storage = AppStorageSizes.cached }
            let version = state.contentVersion
            let changed = measuredVersion.map { $0 != version } ?? false
            measuredVersion = version
            if let measured = await AppStorageSizes.current(remeasure: changed) {
                storage = measured
            }
        }
    }

    private static let bytes = ByteCountFormatStyle(style: .file)

    @ViewBuilder
    private var storageSection: some View {
        VStack(alignment: .leading, spacing: Design.QueueTab.queueSectionGap) {
            StatsSectionTitle("Storage")
            HStack(spacing: Design.QueueTab.queueStorageStatGap) {
                StatNumber(value: storage.map { $0.total.formatted(Self.bytes) } ?? "—", label: "App size")
                if let free = storage?.free {
                    StatNumber(value: free.formatted(Self.bytes), label: "Free on iPhone")
                }
            }
            .padding(.horizontal, StatsLook.gutter)
            if let storage {
                VStack(spacing: 0) {
                    ForEach(storage.rows) { row in
                        VStack(alignment: .leading, spacing: 0) {
                            StatsRow(icon: row.category.icon, title: row.category.rawValue) {
                                Text(row.size.formatted(Self.bytes))
                                    .monospacedDigit()
                            }
                            StatsShareBar(share: row.share)
                                .padding(.leading, StatsLook.gutter + Design.QueueTab.queueTabViewLeadingPadding)
                                .padding(.trailing, StatsLook.gutter)
                                .padding(.bottom, StatsLook.rowPadding)
                        }
                    }
                }
                if storage.rows.contains(where: { $0.category == .clean }) {
                    DestructiveButton("Delete Clean Versions") {
                        CleanLibrary.shared.removeAll()
                        Task { if let measured = await AppStorageSizes.current(remeasure: true) { self.storage = measured } }
                    }
                    .padding(.horizontal, StatsLook.gutter)
                }
            } else {
                StatsRow(title: "Measuring…") { ProgressView() }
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
            section("Downloads") {
                if let status = downloader.activeBatchStatus {
                    StatsRow(title: status)
                }
                ForEach(pending, id: \.id) { batch in
                    StatsRow(title: batch.label,
                             detail: batch.automatic == true ? "Auto download, waiting" : "Waiting") {
                        Text("\(batch.items.count) songs")
                    }
                }
                ForEach(rows, id: \.id) { row in
                    StatsRow(title: title(row.id), detail: state.song(row.id)?.artistName) {
                        DownloadProgressMark(progress: row.progress)
                    }
                }
            }
        }
    }

    private var nowSection: some View {
        section("Now") {
            if activity.running.isEmpty {
                StatsRow(title: "Nothing running")
            }
            ForEach(activity.running) { row in
                StatsRow(title: row.title, detail: row.detail) {
                    HStack(spacing: Design.Space.xs) {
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
            section("Recent") {
                ForEach(activity.recent) { row in
                    StatsRow(title: row.title, detail: row.detail) {
                        HStack(spacing: Design.Space.xs) {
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
        section("Caches") {
            ForEach(activity.caches) { cache in
                StatsRow(title: cache.name, detail: "\(cache.entries) in memory") {
                    Text("\(cache.hits) hits, \(cache.misses) misses")
                        .monospacedDigit()
                }
            }
        }
    }

    private var librarySection: some View {
        VStack(alignment: .leading, spacing: Design.QueueTab.queueSectionGap) {
            StatsSectionTitle("Library")
            HStack(spacing: Design.Space.l) {
                libraryStat(state.albumIDs.count, "Albums")
                libraryStat(state.songs.count, "Songs")
                libraryStat(state.favorites.count, "Favorites")
                libraryStat(state.playlistIDs.count, "Playlists")
            }
            .padding(.horizontal, StatsLook.gutter)
            VStack(spacing: 0) {
                if let scan = activity.scan {
                    StatsRow(title: scan.album.map { "Scanning \($0)" } ?? "Checking the library folder",
                             detail: scan.total > 0 ? "\(scan.done) of \(scan.total) songs" : nil) {
                        ProgressView()
                    }
                } else {
                    StatsRow(title: "Library up to date",
                             detail: activity.scanFinished.map { "Checked \($0.formatted(date: .omitted, time: .shortened))" }) {
                        Image(icon: "checkmark")
                    }
                }
                StatsRow(title: "Up Next") {
                    Text("\(state.queue.count) songs").monospacedDigit()
                }
            }
        }
    }

    private func libraryStat(_ count: Int, _ label: String) -> some View {
        StatNumber(value: "\(count)", label: label)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: Design.Space.xs) {
            StatsSectionTitle(title)
            VStack(spacing: 0) { content() }
        }
    }
}

private struct DownloadProgressMark: View {
    let progress: OfflineDownloadManager.JobProgress

    var body: some View {
        if progress.error != nil {
            Text("Failed")
        } else if progress.isCompleted {
            Image(icon: "checkmark")
        } else {
            DownloadRing(progress: progress.progress, diameter: 20)
        }
    }
}
