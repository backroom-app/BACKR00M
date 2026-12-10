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
            Text("The saved queue for this session is erased. Your listening stats stay as they are.")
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
        session = loaded
        let ids = Array(Set(loaded.queue + loaded.playedIDs))
        let found = await history.items(ids)
        items = found
        let values = Array(found.values)
        available = await Work.background(.utility) {
            Set(values.filter(HistoryStore.isAvailable).map(\.id))
        }
        if let header {
            await plays.loaded()
            let entries = plays.statsEntries
            artists = await Work.background(.utility) { SessionArtists.artists(in: header, entries: entries) }
        }
    }

    @ViewBuilder private func summary(_ session: ListeningSession, _ header: SessionHeader) -> some View {
        Section {
            LabeledContent("Started", value: session.startedAt.formatted(date: .abbreviated, time: .shortened))
            LabeledContent("Ended", value: endText(session))
            LabeledContent("Listening", value: HistoryText.duration(session.heard))
            LabeledContent("Songs in Queue", value: "\(session.queue.count)")
            if let origin = session.origin {
                LabeledContent(originLabel(origin.kind), value: origin.name)
            }
            if session.shuffled { LabeledContent("Shuffle", value: "On") }
            if session.repeatMode != .off { LabeledContent("Repeat", value: session.repeatMode == .one ? "One" : "All") }
            if session.edits > 0 { LabeledContent("Queue Edits", value: "\(session.edits)") }
        }
    }

    private func endText(_ session: ListeningSession) -> String {
        let calendar = Calendar.current
        if calendar.isDate(session.startedAt, inSameDayAs: session.endedAt) {
            return HistoryText.time(session.endedAt)
        }
        return session.endedAt.formatted(date: .abbreviated, time: .shortened)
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

    @ViewBuilder private func playedSection(_ session: ListeningSession) -> some View {
        let played = session.plays
        if !played.isEmpty {
            Section("Played") {
                ForEach(Array((showAllPlayed ? played : Array(played.prefix(Self.preview))).enumerated()), id: \.offset) { _, play in
                    HistorySongRow(item: items[play.id], fallbackTitle: "Unknown Song",
                                   detail: play.heard < 30 ? "Skipped" : nil,
                                   available: available.contains(play.id))
                }
                .listRowInsets(VersionRow.insets)
                if played.count > Self.preview {
                    ShowAllButton(count: played.count, expanded: $showAllPlayed)
                        .frame(maxWidth: .infinity)
                }
            }
        }
    }

    @ViewBuilder private func upNextSection(_ session: ListeningSession) -> some View {
        let rest = session.upNext
        Section(rest.isEmpty ? "Queue" : "Up Next When Saved") {
            if let current = session.current {
                HistorySongRow(item: items[current], fallbackTitle: "Unknown Song",
                               detail: session.elapsed > 1 ? "Stopped at \(SongLength.clock(session.elapsed))" : "Next to play",
                               available: available.contains(current))
                .listRowInsets(VersionRow.insets)
            }
            if rest.isEmpty {
                Text("Nothing was left in the queue.")
                    .foregroundStyle(.secondary)
            }
            ForEach(Array((showAllUpNext ? rest : Array(rest.prefix(Self.preview))).enumerated()), id: \.offset) { _, id in
                HistorySongRow(item: items[id], fallbackTitle: "Unknown Song", available: available.contains(id))
            }
            .listRowInsets(VersionRow.insets)
            if rest.count > Self.preview {
                ShowAllButton(count: rest.count, expanded: $showAllUpNext)
                    .frame(maxWidth: .infinity)
            }
        }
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
