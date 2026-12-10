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
                    Button("Clear Listening Sessions…", icon: "trash", role: .destructive) { clearing = .sessions }
                    Button("Clear Library Changes…", icon: "trash", role: .destructive) { clearing = .changes }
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

enum SessionArtists {
    static let lateRecord: TimeInterval = 300

    static func window(_ header: SessionHeader) -> ClosedRange<Date> {
        header.startedAt...header.endedAt.addingTimeInterval(lateRecord)
    }

    static func seconds(of artist: String, in headers: [SessionHeader], entries: [PlayHistoryEntry]) -> [UUID: TimeInterval] {
        let wanted = artist.lowercased()
        let sorted = entries.filter { $0.item.libraryArtist.lowercased() == wanted }.sorted { $0.playedAt < $1.playedAt }
        var result: [UUID: TimeInterval] = [:]
        for header in headers {
            let range = window(header)
            var low = 0
            var high = sorted.count
            while low < high {
                let mid = (low + high) / 2
                if sorted[mid].playedAt < range.lowerBound { low = mid + 1 } else { high = mid }
            }
            var total: TimeInterval = 0
            while low < sorted.count, sorted[low].playedAt <= range.upperBound {
                total += sorted[low].heardSeconds
                low += 1
            }
            if total > 0 { result[header.id] = total }
        }
        return result
    }

    static func artists(in header: SessionHeader, entries: [PlayHistoryEntry]) -> [(name: String, seconds: TimeInterval)] {
        let range = window(header)
        var totals: [String: (name: String, seconds: TimeInterval)] = [:]
        for entry in entries where range.contains(entry.playedAt) {
            let name = entry.item.libraryArtist
            guard !name.isEmpty else { continue }
            let key = name.lowercased()
            totals[key] = (totals[key]?.name ?? name, (totals[key]?.seconds ?? 0) + entry.heardSeconds)
        }
        return totals.values.sorted { $0.seconds > $1.seconds }
    }

    static func names(_ entries: [PlayHistoryEntry]) -> [String] {
        var counts: [String: (name: String, plays: Int)] = [:]
        for entry in entries {
            let name = entry.item.libraryArtist
            guard !name.isEmpty else { continue }
            let key = name.lowercased()
            counts[key] = (counts[key]?.name ?? name, (counts[key]?.plays ?? 0) + 1)
        }
        return counts.values.sorted { $0.plays != $1.plays ? $0.plays > $1.plays : $0.name < $1.name }.map(\.name)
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

    enum Order: String, CaseIterable, Identifiable {
        case newest = "Most Recent"
        case oldest = "Oldest"
        case listening = "Most Listening"

        var id: String { rawValue }
    }

    private let history = HistoryStore.shared
    @ObservedObject private var plays = PlayHistoryStore.shared
    @State private var mode = Mode.list
    @State private var order = Order.newest
    @State private var artist: String?
    @State private var artistNames: [String] = []
    @State private var artistSeconds: [UUID: TimeInterval] = [:]
    @State private var artworks: [String: MediaItem] = [:]
    @State private var month = Calendar.current.startOfDay(for: Date())
    @State private var day: Date?
    @State private var visibleDays: Set<Date> = []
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

    var body: some View {
        ScrollViewReader { proxy in
            List {
                if mode == .list {
                    Section {
                        filters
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
            .safeAreaInset(edge: .top, spacing: 0) {
                if mode != .list { pinnedHeader }
            }
            .onChange(of: jumpTo) { _, target in
                guard let target else { return }
                withAnimation { proxy.scrollTo(target, anchor: .top) }
                jumpTo = nil
            }
            .onChange(of: visibleDays) { _, days in
                guard mode != .list, let top = days.max() else { return }
                day = top
                month = top
                graphPick = graphDays.first { $0.start <= top && top <= $0.end } ?? graphPick
            }
        }
        .overlay { emptyState }
        .task(id: history.revision) { await loadArtwork() }
        .task(id: listingKey) {
            let key = listingKey
            let headers = everything
            let built = await Work.background(.userInitiated) { SessionListing(headers, key: key) }
            guard !Task.isCancelled else { return }
            listing = built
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

    @ViewBuilder private var filters: some View {
        HStack(spacing: 8) {
            Menu {
                Picker("Artist", selection: $artist) {
                    Text("All Artists").tag(String?.none)
                    ForEach(artistNames.prefix(60), id: \.self) { Text($0).tag(String?.some($0)) }
                }
            } label: {
                FilterPill(text: artist ?? "All Artists", fills: true)
            }
            Menu {
                Picker("Order", selection: $order) {
                    ForEach(Order.allCases) { Text(orderTitle($0)).tag($0) }
                }
            } label: {
                FilterPill(text: orderTitle(order), fills: true)
            }
            Menu {
                Picker("View", selection: $mode) {
                    ForEach(Mode.allCases) { Label($0.rawValue, icon: $0.icon).tag($0) }
                }
            } label: {
                FilterPill(text: mode.rawValue, fills: true)
            }
        }
    }

    private func orderTitle(_ order: Order) -> String {
        order == .listening && artist != nil ? "Most \(artist ?? "") Listening" : order.rawValue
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
        VStack(spacing: 8) {
            filters
            if mode == .calendar {
                HistoryMonthView(month: $month, active: listing?.activeDays ?? [],
                                 selected: Binding(get: { day }, set: { pick($0) }))
            } else {
                HistoryActivityGraph(days: graphDays, window: $graphWindow,
                                     picked: Binding(get: { graphPick }, set: { pickBar($0) }))
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
        .background(Color.black)
    }

    @ViewBuilder private var dayList: some View {
        ForEach(days, id: \.day) { group in
            Section {
                ForEach(group.sessions) { row($0) }
            } header: {
                Text(HistoryText.day(group.day))
                    .onAppear { visibleDays.insert(group.day) }
                    .onDisappear { visibleDays.remove(group.day) }
            }
            .id(group.day)
        }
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

private struct FilterPill: View {
    let text: String
    var icon: String?
    var fills = false

    var body: some View {
        HStack(spacing: 4) {
            if let icon {
                Image(icon: icon)
                    .font(.caption2.weight(.semibold))
            }
            Text(text)
                .font(.footnote.weight(.semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.85)
            Image(icon: "chevron.down")
                .font(.caption2.weight(.semibold))
        }
        .foregroundStyle(.white)
        .padding(.horizontal, fills ? 10 : 12)
        .frame(maxWidth: fills ? .infinity : nil, minHeight: 32)
        .background(Capsule().fill(Color(uiColor: .tertiarySystemFill)))
    }
}

struct HistoryMonthView: View {
    @Binding var month: Date
    let active: Set<Date>
    @Binding var selected: Date?
    private let calendar = Calendar.current

    private var monthStart: Date {
        calendar.date(from: calendar.dateComponents([.year, .month], from: month)) ?? month
    }

    private var cells: [Date?] {
        guard let range = calendar.range(of: .day, in: .month, for: monthStart) else { return [] }
        let weekday = calendar.component(.weekday, from: monthStart)
        let lead = (weekday - calendar.firstWeekday + 7) % 7
        let days = range.compactMap { calendar.date(byAdding: .day, value: $0 - 1, to: monthStart) }
        return Array(repeating: nil, count: lead) + days.map { Optional($0) }
    }

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                Text(monthStart.formatted(.dateTime.month(.wide).year()))
                    .font(.headline)
                    .foregroundStyle(.white)
                Spacer()
                stepButton("chevron.left", label: "Previous Month", by: -1)
                stepButton("chevron.right", label: "Next Month", by: 1)
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 7), spacing: 6) {
                ForEach(Array(weekdaySymbols.enumerated()), id: \.offset) { _, symbol in
                    Text(symbol)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
                ForEach(Array(cells.enumerated()), id: \.offset) { _, date in
                    if let date {
                        dayCell(date)
                    } else {
                        Color.clear.frame(height: 36)
                    }
                }
            }
        }
        .padding(.vertical, 6)
    }

    private var weekdaySymbols: [String] {
        let symbols = calendar.veryShortStandaloneWeekdaySymbols
        let first = calendar.firstWeekday - 1
        return Array(symbols[first...] + symbols[..<first])
    }

    private func stepButton(_ icon: String, label: String, by step: Int) -> some View {
        Button {
            month = calendar.date(byAdding: .month, value: step, to: monthStart) ?? month
        } label: {
            Image(icon: icon)
                .font(.body.weight(.semibold))
                .foregroundStyle(.white)
                .frame(width: 36, height: 36)
                .glassEffect(.regular.interactive(), in: .circle)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }

    private func dayCell(_ date: Date) -> some View {
        let day = calendar.startOfDay(for: date)
        let listened = active.contains(day)
        let isSelected = selected == day
        return Button {
            selected = day
        } label: {
            VStack(spacing: 2) {
                Text("\(calendar.component(.day, from: date))")
                    .font(.callout.weight(listened ? .semibold : .regular))
                    .foregroundStyle(isSelected ? Color.black : listened ? Color.white : Color.secondary)
                    .frame(width: 32, height: 28)
                    .background { if isSelected { Circle().fill(.white) } }
                Circle()
                    .fill(listened ? Color.white : Color.clear)
                    .frame(width: 4, height: 4)
            }
            .frame(height: 36)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(date.formatted(date: .complete, time: .omitted) + (listened ? ", listened" : ""))
    }
}

struct HistoryActivityGraph: View {
    let days: [StatsDay]
    @Binding var window: PlayHistoryStore.StatsWindow
    @Binding var picked: StatsDay?

    private var maxSeconds: Double { max(days.map(\.seconds).max() ?? 0, 1) }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(picked.map { HistoryText.duration($0.seconds) + " listened" } ?? "Tap a bar to jump to it")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                Menu {
                    Picker("Period", selection: $window) {
                        ForEach(PlayHistoryStore.StatsWindow.allCases) { Text($0.rawValue).tag($0) }
                    }
                } label: {
                    FilterPill(text: window.shortLabel, icon: "calendar")
                }
            }
            HStack(alignment: .bottom, spacing: 2) {
                ForEach(days) { day in
                    Button {
                        picked = day
                    } label: {
                        VStack(spacing: 0) {
                            Spacer(minLength: 0)
                            UnevenRoundedRectangle(topLeadingRadius: 2, topTrailingRadius: 2)
                                .fill(picked?.id == day.id ? Color.white : Color(uiColor: .systemGray4))
                                .frame(height: max(3, 110 * CGFloat(day.seconds / maxSeconds)))
                        }
                        .frame(maxWidth: .infinity)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(HistoryText.day(day.start)), \(HistoryText.duration(day.seconds))")
                }
            }
            .frame(height: 110)
            if let first = days.first, let last = days.last {
                HStack {
                    Text(first.start.formatted(Date.FormatStyle().month(.abbreviated).day()))
                    Spacer()
                    Text(last.end.formatted(Date.FormatStyle().month(.abbreviated).day()))
                }
                .font(.caption2)
                .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 6)
    }
}

struct SessionListing: Sendable {
    struct Key: Equatable, Sendable {
        let revision: Int
        let current: SessionHeader?
        let order: HistorySessionsView.Order
        let artist: String?
        let seconds: [UUID: TimeInterval]
    }

    struct Day: Sendable {
        let day: Date
        let sessions: [SessionHeader]
    }

    let key: Key
    let sessions: [SessionHeader]
    let days: [Day]
    let activeDays: Set<Date>
    let continued: [UUID: String]
    let currentID: UUID?

    init(_ headers: [SessionHeader], key: Key) {
        self.key = key
        currentID = key.current?.id
        var list = headers
        if key.artist != nil { list = list.filter { key.seconds[$0.id] != nil } }
        switch key.order {
        case .newest:
            list.sort { $0.startedAt > $1.startedAt }
        case .oldest:
            list.sort { $0.startedAt < $1.startedAt }
        case .listening:
            list.sort {
                let a = key.artist == nil ? $0.heard : key.seconds[$0.id] ?? 0
                let b = key.artist == nil ? $1.heard : key.seconds[$1.id] ?? 0
                return a != b ? a > b : $0.startedAt > $1.startedAt
            }
        }
        sessions = list
        days = SessionCalendar.byDay(list).map { Day(day: $0.day, sessions: $0.sessions) }
        activeDays = SessionCalendar.activeDays(key.artist == nil ? headers : list)
        let byID = Dictionary(headers.map { ($0.id, $0) }) { first, _ in first }
        var continued: [UUID: String] = [:]
        for header in list {
            if let line = HistoryText.continued(header, parent: header.parent.flatMap { byID[$0] }) {
                continued[header.id] = line
            }
        }
        self.continued = continued
    }
}
