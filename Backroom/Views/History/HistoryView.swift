import SwiftUI

struct HistoryView: View {
    enum Part: String, CaseIterable, Identifiable {
        case sessions = "Sessions"
        case changes = "Library Changes"

        var id: String { rawValue }
    }

    @State private var part: Part
    @State private var clearing: Part?
    private let history = HistoryStore.shared

    init(part: Part = .sessions) {
        _part = State(initialValue: part)
    }

    var body: some View {
        VStack(spacing: 0) {
            Picker("History", selection: $part) {
                ForEach(Part.allCases) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, StatsLook.gutter)
            .padding(.vertical, 8)
            switch part {
            case .sessions: HistorySessionsView()
            case .changes: LibraryChangesView()
            }
        }
        .background(Color.black.ignoresSafeArea())
        .navigationTitle("History")
        .navigationBarTitleDisplayMode(.inline)
        .hidesToolbarBackground()
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                TopBarMenu(systemName: "ellipsis", label: "More") {
                    Button("Clear Listening Sessions…", menuIcon: "trash", role: .destructive) { clearing = .sessions }
                    Button("Clear Library Changes…", menuIcon: "trash", role: .destructive) { clearing = .changes }
                }
            }
        }
        .alert(clearTitle, isPresented: Binding(get: { clearing != nil }, set: { if !$0 { clearing = nil } })) {
            Button("Clear", role: .destructive) {
                switch clearing {
                case .sessions: history.eraseSessions()
                case .changes: history.eraseLibraryHistory()
                case nil: break
                }
                clearing = nil
            }
            Button("Cancel", role: .cancel) { clearing = nil }
        } message: {
            Text(clearing == .changes
                 ? "Earlier versions of your playlists and the changes list are erased. Your playlists stay as they are now."
                 : "Saved sessions are erased. Your listening stats stay as they are.")
        }
    }

    private var clearTitle: String {
        clearing == .changes ? "Clear Library Changes?" : "Clear Listening Sessions?"
    }
}

struct HistorySessionsView: View {
    enum Mode: String, CaseIterable, Identifiable {
        case list = "List"
        case calendar = "Calendar"
        case graph = "Graph"

        var id: String { rawValue }

        var icon: String {
            switch self {
            case .list: "list.bullet"
            case .calendar: "calendar"
            case .graph: "chart.bar"
            }
        }
    }

    private let history = HistoryStore.shared
    @ObservedObject private var plays = PlayHistoryStore.shared
    @State private var mode = Mode.list
    @State private var order = SessionListing.Order.newest
    @State private var artist: String?
    @State private var artistNames: [String] = []
    @State private var artistSeconds: [UUID: TimeInterval] = [:]
    @State private var artworks: [String: MediaItem] = [:]
    @State private var month = Calendar.current.startOfDay(for: Date())
    @State private var day: Date?
    @State private var topDay: Date?
    @State private var rows = SeenRows()
    @State private var jumpTo: Date?
    @State private var graphWindow = PlayHistoryStore.StatsWindow.months1
    @State private var graphDays: [StatsDay] = []
    @State private var graphPick: StatsDay?
    @State private var notice: String?
    @State private var listing: SessionListing?

    private var current: SessionHeader? {
        guard let active = history.activeSession, SessionTracker.keeps(active) else { return nil }
        return SessionHeader(active, chunk: "")
    }

    private var everything: [SessionHeader] {
        history.sessions + (current.map { [$0] } ?? [])
    }

    private var shown: [SessionHeader] { listing?.sessions ?? [] }
    private var days: [SessionListing.Day] { listing?.days ?? [] }

    private var listingKey: SessionListing.Key {
        SessionListing.Key(revision: history.revision, current: current, order: order, artist: artist,
                           seconds: artistSeconds)
    }

    private static let seenShare = 0.5

    var body: some View {
        VStack(spacing: 0) {
            if mode != .list { pinnedHeader }
            ScrollViewReader { proxy in
                List {
                    if mode == .list {
                        Section {
                            SessionFilters(artist: $artist, order: $order, mode: $mode, artistNames: artistNames)
                        }
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                    }
                    switch mode {
                    case .list: listMode
                    case .calendar, .graph: dayList
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .onChange(of: jumpTo) { _, target in
                    guard let target else { return }
                    withAnimation { proxy.scrollTo(target, anchor: .top) }
                    jumpTo = nil
                }
                .onChange(of: topDay) { _, top in
                    guard mode != .list, let top else { return }
                    day = top
                    month = top
                    graphPick = graphDays.first { $0.start <= top && top <= $0.end } ?? graphPick
                }
                .onChange(of: mode) {
                    rows = SeenRows()
                    topDay = nil
                }
            }
            .overlay { emptyState }
        }
        .task(id: history.revision) { await loadArtwork() }
        .task(id: listingKey) {
            let key = listingKey
            let headers = everything
            let built = await Work.background(.userInitiated) { SessionListing(headers, key: key) }
            guard !Task.isCancelled else { return }
            listing = built
            rows.keep(Set(built.sessions.map(\.id)))
            updateTopDay()
        }
        .task(id: plays.statsRevision) {
            await plays.loaded()
            let entries = plays.statsEntries
            artistNames = await Work.background(.utility) { SessionArtists.names(entries) }
        }
        .task(id: FilterKey(artist: artist, revision: history.revision, plays: plays.statsRevision)) { await filter() }
        .task(id: GraphKey(window: graphWindow, plays: plays.statsRevision)) {
            let entries = plays.statsEntries
            let window = graphWindow
            graphDays = await Work.background(.utility) { StatsDaily.days(entries: entries, window: window) }
            graphPick = nil
        }
        .alert("Session", isPresented: Binding(get: { notice != nil }, set: { if !$0 { notice = nil } })) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(notice ?? "")
        }
    }

    private struct FilterKey: Equatable {
        let artist: String?
        let revision: Int
        let plays: Int
    }

    private struct GraphKey: Equatable {
        let window: PlayHistoryStore.StatsWindow
        let plays: Int
    }

    @ViewBuilder private var listMode: some View {
        if order == .newest {
            ForEach(days, id: \.day) { group in
                Section(HistoryText.day(group.day)) {
                    ForEach(group.sessions) { row($0) }
                }
            }
        } else {
            Section {
                ForEach(shown) { row($0) }
            }
        }
    }

    private var pinnedHeader: some View {
        SessionsPinnedHeader(
            shown: SessionsHeaderShown(mode: mode, artist: artist, order: order, artistNames: artistNames,
                                       month: month, activeDays: listing?.activeDays ?? [], day: day,
                                       graphDays: graphDays, window: graphWindow, picked: graphPick),
            actions: SessionsPinnedHeader.Actions(artist: { artist = $0 }, order: { order = $0 }, mode: { mode = $0 },
                                                  month: { month = $0 }, day: { pick($0) },
                                                  window: { graphWindow = $0 }, bar: { pickBar($0) }))
        .equatable()
    }

    @ViewBuilder private var dayList: some View {
        ForEach(days, id: \.day) { group in
            Section {
                ForEach(group.sessions) { header in
                    row(header)
                        .onScrollVisibilityChange(threshold: Self.seenShare) { visible in
                            rows.mark(header.id, day: group.day, visible: visible)
                            updateTopDay()
                        }
                }
            } header: {
                Text(HistoryText.day(group.day))
            }
            .id(group.day)
        }
    }

    private func updateTopDay() {
        let top = rows.top(in: days.map(\.day))
        if top != topDay { topDay = top }
    }

    private func pick(_ picked: Date?) {
        day = picked
        guard let picked else { return }
        let starts = days.map(\.day)
        jumpTo = starts.first { $0 <= picked } ?? starts.last
    }

    private func pickBar(_ bar: StatsDay?) {
        graphPick = bar
        guard let bar else { return }
        let starts = days.map(\.day)
        jumpTo = starts.first { $0 <= bar.end } ?? starts.last
    }

    private func row(_ header: SessionHeader) -> some View {
        let isNow = header.id == listing?.currentID
        return NavigationLink {
            SessionDetailView(sessionID: header.id)
        } label: {
            SessionRow(header: header, artwork: header.artworkID.flatMap { artworks[$0] },
                       continuedFrom: listing?.continued[header.id], isNow: isNow)
        }
        .contextMenu {
            if !isNow {
                Button("Resume Session", icon: "play.fill") { resume(header.id) }
            }
        }
        .listRowBackground(Color.black)
        .deleteSwipeAction(enabled: !isNow) { history.deleteSession(header.id) }
    }

    private func resume(_ id: UUID) {
        Task {
            guard let session = await history.session(id) else {
                notice = "This session could not be read."
                return
            }
            let result = await SessionRecorder.shared.restore(session, player: MusicBackend.shared.player)
            if let message = result.message { notice = message }
        }
    }

    @ViewBuilder private var emptyState: some View {
        if !history.isLoaded {
            ProgressView()
        } else if everything.isEmpty {
            ContentUnavailableView("No Sessions Yet", icon: "clock.arrow.circlepath",
                                   description: Text("Listen for a little while and your sessions show up here, ready to pick back up."))
        } else if artist != nil, listing?.key.artist == artist, shown.isEmpty, mode != .graph {
            ContentUnavailableView("No Sessions with \(artist ?? "")", icon: "music.mic",
                                   description: Text("Saved sessions where you listened to this artist show up here."))
        }
    }

    private func loadArtwork() async {
        let ids = everything.compactMap(\.artworkID).filter { artworks[$0] == nil }
        guard !ids.isEmpty else { return }
        let found = await history.items(ids)
        artworks.merge(found) { _, new in new }
    }

    private func filter() async {
        guard let artist else {
            artistSeconds = [:]
            return
        }
        await plays.loaded()
        let entries = plays.statsEntries
        let headers = everything
        artistSeconds = await Work.background(.utility) { SessionArtists.seconds(of: artist, in: headers, entries: entries) }
    }
}

@MainActor
private final class SeenRows {
    private var days: [UUID: Date] = [:]

    func mark(_ id: UUID, day: Date, visible: Bool) {
        days[id] = visible ? day : nil
    }

    func keep(_ ids: Set<UUID>) {
        days = days.filter { ids.contains($0.key) }
    }

    func top(in order: [Date]) -> Date? {
        let shown = Set(days.values)
        return order.first(where: shown.contains)
    }
}
