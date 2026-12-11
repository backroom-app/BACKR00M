import SwiftUI

struct SessionDetailView: View {
    let sessionID: UUID
    private let history = HistoryStore.shared
    @ObservedObject private var plays = PlayHistoryStore.shared
    @Environment(\.dismiss) private var dismiss
    @State private var session: ListeningSession?
    @State private var missing = false
    @State private var items: [String: MediaItem] = [:]
    @State private var available: Set<String> = []
    @State private var artists: [(name: String, seconds: TimeInterval)] = []
    @State private var showAllPlayed = false
    @State private var showAllUpNext = false
    @State private var confirmDelete = false
    @State private var notice: String?
    @State private var resuming = false

    private static let preview = 25

    private var header: SessionHeader? {
        history.sessions.first { $0.id == sessionID } ?? session.map { SessionHeader($0, chunk: "") }
    }

    var body: some View {
        List {
            if let session, let header {
                summary(session, header)
                ListActionSection {
                    Button {
                        resume(session)
                    } label: {
                        Label(session.id == history.activeSession?.id ? "Play from Here Again" : "Resume Session", icon: "play.fill")
                    }
                    .buttonStyle(.universal)
                    .disabled(resuming)
                }
                related(header)
                playedSection(session)
                upNextSection(session)
                artistSection
            }
        }
        .listStyle(.insetGrouped)
        .listBoxGap()
        .scrollContentBackground(.hidden)
        .background(Color.black.ignoresSafeArea())
        .navigationTitle(header.map { SessionCalendar.title($0) } ?? "Session")
        .navigationBarTitleDisplayMode(.inline)
        .hidesToolbarBackground()
        .overlay {
            if missing {
                ContentUnavailableView("Session Unavailable", icon: "exclamationmark.triangle",
                                       description: Text("This session was erased or could not be read."))
            } else if session == nil {
                ProgressView()
            }
        }
        .toolbar {
            if session != nil, session?.id != history.activeSession?.id {
                ToolbarItem(placement: .topBarTrailing) {
                    TopBarMenu(systemName: "ellipsis", label: "More") {
                        Button("Delete Session", icon: "trash", role: .destructive) { confirmDelete = true }
                    }
                }
            }
        }
        .alert("Delete This Session?", isPresented: $confirmDelete) {
            Button("Delete", role: .destructive) {
                history.deleteSession(sessionID)
                dismiss()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("The saved queue for this session is erased. Your plays in History stay as they are.")
        }
        .alert("Session", isPresented: Binding(get: { notice != nil }, set: { if !$0 { notice = nil } })) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(notice ?? "")
        }
        .task(id: history.revision) { await load() }
    }

    private func load() async {
        guard let loaded = await history.session(sessionID) else {
            missing = session == nil
            return
        }
        let ids = Array(Set(loaded.queue + loaded.playedIDs))
        let found = await history.items(ids)
        let values = Array(found.values)
        let availableIDs = await Work.background(.utility) {
            Set(values.filter(HistoryStore.isAvailable).map(\.id))
        }
        let window = header ?? SessionHeader(loaded, chunk: "")
        await plays.loaded()
        let entries = plays.statsEntries
        let heardArtists = await Work.background(.utility) { SessionArtists.artists(in: window, entries: entries) }
        items = found
        available = availableIDs
        artists = heardArtists
        session = loaded
    }

    @ViewBuilder private func summary(_ session: ListeningSession, _ header: SessionHeader) -> some View {
        Section {
            VStack(alignment: .leading, spacing: Design.Space.ml) {
                Text(HistoryText.span(session.startedAt, session.endedAt))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                StatNumberRow(numbers: HistoryText.numbers(session, artists: artists.count))
            }
            .listRowBackground(Color.clear)
        }
        if session.origin != nil || session.shuffled || session.repeatMode != .off || session.edits > 0 {
            Section {
                if let origin = session.origin {
                    LabeledContent(originLabel(origin.kind), value: origin.name)
                }
                if session.shuffled { LabeledContent("Shuffle", value: "On") }
                if session.repeatMode != .off { LabeledContent("Repeat", value: session.repeatMode == .one ? "One" : "All") }
                if session.edits > 0 { LabeledContent("Queue Edits", value: "\(session.edits)") }
            }
        }
    }

    private func originLabel(_ kind: SessionOrigin.Kind) -> String {
        switch kind {
        case .playlist: "Playlist"
        case .album: "Album"
        case .songs: "From"
        }
    }

    @ViewBuilder private func related(_ header: SessionHeader) -> some View {
        let all = history.sessions
        let ancestry = SessionCalendar.ancestry(of: header, in: all)
        let continuations = SessionCalendar.continuations(of: header.id, in: all)
        if header.parent != nil || !continuations.isEmpty {
            Section("Related Sessions") {
                if let parent = ancestry.first {
                    NavigationLink {
                        SessionDetailView(sessionID: parent.id)
                    } label: {
                        relatedRow("Resumed from \(SessionCalendar.title(parent)), \(HistoryText.shortDay(parent.startedAt))", parent)
                    }
                    if let original = ancestry.last, ancestry.count > 1 {
                        NavigationLink {
                            SessionDetailView(sessionID: original.id)
                        } label: {
                            relatedRow("View Original Session", original)
                        }
                    }
                } else if header.parent != nil {
                    Text("Resumed from a session that was erased.")
                        .foregroundStyle(.secondary)
                }
                ForEach(continuations) { child in
                    NavigationLink {
                        SessionDetailView(sessionID: child.id)
                    } label: {
                        relatedRow(continuations.count > 1 ? "Resumed \(continuations.count) more times" : "Resumed Later", child)
                    }
                }
            }
        }
    }

    private func relatedRow(_ title: String, _ header: SessionHeader) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
            Text(header.startedAt.formatted(date: .abbreviated, time: .shortened))
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    private func playedSection(_ session: ListeningSession) -> some View {
        songSection("Played", lines: session.plays.map { HistorySongLine(id: $0.id, detail: $0.heard < 30 ? "Skipped" : nil) },
                    expanded: $showAllPlayed)
    }

    private func upNextSection(_ session: ListeningSession) -> some View {
        let rest = session.upNext
        let now = session.current.map {
            HistorySongLine(id: $0, detail: session.elapsed > 1 ? "Stopped at \(SongLength.clock(session.elapsed))" : "Next to play")
        }
        let left = HistoryText.queueLeft(hasCurrent: now != nil, upNext: rest.count)
        return songSection(left.title,
                           lines: (now.map { [$0] } ?? []) + rest.map { HistorySongLine(id: $0) },
                           expanded: $showAllUpNext, note: left.note)
    }

    private func songSection(_ title: String, lines: [HistorySongLine], expanded: Binding<Bool>, note: String? = nil) -> some View {
        HistorySongSection(title: title, lines: lines, preview: Self.preview, expanded: expanded, note: note,
                           item: { items[$0] }, isAvailable: { available.contains($0) })
    }

    @ViewBuilder private var artistSection: some View {
        if !artists.isEmpty {
            Section("Artists") {
                ForEach(artists.prefix(10), id: \.name) { artist in
                    LabeledContent(artist.name, value: HistoryText.duration(artist.seconds))
                }
            }
        }
    }

    private func resume(_ session: ListeningSession) {
        resuming = true
        Task {
            let result = await SessionRecorder.shared.restore(session, player: MusicBackend.shared.player)
            resuming = false
            if let message = result.message { notice = message }
        }
    }
}
