import SwiftUI

struct HistorySessionPlays<Row: View>: View {
    @ViewBuilder let row: (PlayHistoryEntry) -> Row

    private let history = HistoryStore.shared
    @ObservedObject private var store = PlayHistoryStore.shared
    @ObservedObject private var mod = ModSettings.shared
    @State private var order = PlaySessions.Order.newest
    @State private var artist: String?
    @State private var artistNames: [String] = []
    @State private var listing: PlaySessions.Listing<PlayHistoryEntry>?
    @State private var folds = SessionFolds()
    @State private var shown = Self.page
    @State private var opened: UUID?
    @State private var notice: String?

    private static var page: Int { 30 }

    private var current: SessionHeader? {
        guard let active = history.activeSession, SessionTracker.keeps(active) else { return nil }
        return SessionHeader(active, chunk: "")
    }

    private var key: PlaySessions.Key {
        PlaySessions.Key(plays: store.statsRevision, sessions: history.revision, current: current,
                         order: order, artist: artist, places: mod.sessionPlaces)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Design.Stats.historyRowGap) {
            SessionFilters(artist: $artist, order: $order, artistNames: artistNames)
                .padding(.horizontal, Design.Page.side)
            if let listing, listing.sessions.isEmpty, let artist {
                Text("No plays of \(artist) yet.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, Design.Page.side)
            }
            LazyVStack(alignment: .leading, spacing: 0) {
                ForEach(Array((listing?.sessions ?? []).prefix(shown))) { session in
                    sessionBlock(session)
                }
            }
        }
        .navigationDestination(item: $opened) { SessionDetailView(sessionID: $0) }
        .task(id: key) {
            let key = key
            let plays = store.plays
            let headers = history.sessions
            let built = await Work.background(.userInitiated) { PlaySessions.listing(plays, headers: headers, key: key) }
            guard !Task.isCancelled else { return }
            listing = built
        }
        .task(id: store.statsRevision) {
            await store.loaded()
            let entries = store.statsEntries
            artistNames = await Work.background(.utility) { SessionArtists.names(entries) }
        }
        .onChange(of: order) { shown = Self.page }
        .onChange(of: artist) { shown = Self.page }
        .toast($notice)
    }

    @ViewBuilder private func sessionBlock(_ session: PlaySession<PlayHistoryEntry>) -> some View {
        let open = folds.isOpen(session.id, end: session.end, now: Date())
        header(session, open: open)
            .onAppear { if session.id == listing?.sessions.prefix(shown).last?.id { shown += Self.page } }
        if open {
            ForEach(session.plays) { row($0) }
        }
    }

    private func header(_ session: PlaySession<PlayHistoryEntry>, open: Bool) -> some View {
        let isNow = session.id == listing?.currentID
        return HStack(spacing: Design.Space.l) {
            Button {
                withAnimation(.snappy) { folds.toggle(session.id) }
            } label: {
                HStack(spacing: Design.Space.l) {
                    Image(icon: "chevron.down")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Palette.secondaryText)
                        .rotationEffect(.degrees(open ? 0 : -90))
                    VStack(alignment: .leading, spacing: Design.Space.xxs) {
                        Text(isNow ? "Listening Now" : listing?.titles[session.id] ?? "")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                        Text(HistoryText.sessionLine(start: session.start, songs: session.plays.count, heard: session.heard))
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                        if let continued = listing?.continued[session.id] {
                            Label(continued, icon: "arrow.clockwise")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                    }
                    Spacer(minLength: Design.Space.m)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(open ? "Collapse" : "Expand")
            if let id = session.header?.id {
                Button { opened = id } label: {
                    Image(icon: "info.circle")
                        .font(.body)
                        .foregroundStyle(.white)
                        .frame(width: Design.Control.tap, height: Design.Control.tap)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Show Session")
            }
        }
        .padding(.vertical, Design.Space.ml)
        .padding(.horizontal, Design.Page.side)
        .contextMenu {
            if let id = session.header?.id {
                Button("Show Session", icon: "info.circle") { opened = id }
                if !isNow {
                    Button("Resume Session", icon: "play.fill") { resume(id) }
                    Button("Delete Session", icon: "trash", role: .destructive) { history.deleteSession(id) }
                }
            }
        }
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
}
