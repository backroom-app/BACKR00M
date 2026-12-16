import SwiftUI

@MainActor final class HistoryJump: ObservableObject {
    static let shared = HistoryJump()
    @Published var range: DateInterval?
}

struct HistorySessionPlays<Row: View>: View {
    @ViewBuilder let row: (PlayHistoryEntry) -> Row

    private let history = HistoryStore.shared
    private let plays = PlayHistory.shared
    @ObservedObject private var mod = ModSettings.shared
    @ObservedObject private var jump = HistoryJump.shared
    @State private var order = PlaySessions.Order.newest
    @State private var artist: String?
    @State private var artistNames: [String] = []
    @State private var listing: PlaySessions.Listing<PlayHistoryEntry>?
    @State private var folds = SessionFolds()
    @State private var shown = Self.page
    @State private var opened: UUID?
    @State private var notice: Notice?

    private static var page: Int { 30 }

    private var current: SessionHeader? {
        guard let active = history.activeSession, SessionTracker.keeps(active) else { return nil }
        return SessionHeader(active, chunk: "")
    }

    private var key: PlaySessions.Key {
        PlaySessions.Key(plays: plays.playsVersion, sessions: history.revision, current: current,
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
            ScrollViewReader { proxy in
                LazyVStack(alignment: .leading, spacing: 0) {
                    ForEach(Array((listing?.sessions ?? []).prefix(shown))) { session in
                        sessionBlock(session)
                    }
                }
                .onChange(of: jump.range) { _, range in jumpTo(range, proxy) }
            }
        }
        .navigationDestination(item: $opened) { SessionDetailView(sessionID: $0) }
        .task(id: key) {
            let built = await plays.sessions(key)
            guard !Task.isCancelled else { return }
            listing = built
        }
        .task(id: plays.playsVersion) {
            artistNames = await plays.artistNames()
        }
        .onChange(of: order) { shown = Self.page }
        .onChange(of: artist) { shown = Self.page }
        .toast($notice)
    }

    private func jumpTo(_ range: DateInterval?, _ proxy: ScrollViewProxy) {
        guard let range, let sessions = listing?.sessions,
              let id = PlaySessions.jump(sessions, to: range),
              let index = sessions.firstIndex(where: { $0.id == id }) else { return }
        if index >= shown { shown = index + Self.page }
        proxy.scrollTo(Self.anchor(id), anchor: .top)
    }

    private static func anchor(_ id: String) -> String { "session-\(id)" }

    @ViewBuilder private func sessionBlock(_ session: PlaySession<PlayHistoryEntry>) -> some View {
        let open = folds.isOpen(session.id, end: session.end, now: Date())
        VStack(alignment: .leading, spacing: 0) {
            if let day = listing?.heads[session.id] {
                Text(HistoryText.day(day))
                    .font(.title3.weight(.bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, Design.Page.side)
                    .padding(.top, Design.Space.l)
                    .padding(.bottom, Design.Space.s)
            }
            header(session, open: open)
        }
        .padding(.top, session.id == listing?.sessions.first?.id ? 0 : Design.Space.l)
        .id(Self.anchor(session.id))
        .onAppear { if session.id == listing?.sessions.prefix(shown).last?.id { shown += Self.page } }
        if open {
            ForEach(session.plays) { row($0) }
        }
    }

    private func header(_ session: PlaySession<PlayHistoryEntry>, open: Bool) -> some View {
        let isNow = session.id == listing?.currentID
        return HStack(spacing: Design.Space.l) {
            Button {
                if let id = session.header?.id {
                    opened = id
                } else {
                    withAnimation(.snappy) { folds.toggle(session.id) }
                }
            } label: {
                HStack(spacing: Design.Space.l) {
                    let cover = PlaySessions.cover(session.plays) { play in play.item.albumTitle.map { $0 + "\n" + play.item.artistName + PlayArt.apart(play.item) } }?.item
                    ArtworkView(url: cover?.artworkURL, size: Design.Stats.sessionArt)
                        .animatedCover(album: mod.animatedCovers ? PlayArt.motionAlbum(cover) : nil, artist: cover?.coverArtist,
                                       side: Design.Stats.sessionArt)
                    VStack(alignment: .leading, spacing: Design.Space.xxs) {
                        Text(isNow ? "Listening Now" : listing?.titles[session.id] ?? "")
                            .font(.body.weight(.semibold))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                        Text(HistoryText.sessionLine(start: session.start, songs: session.plays.count, heard: session.heard))
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                        if let place = listing?.places[session.id] {
                            Label(place, icon: "location.fill")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                        if let continued = listing?.continued[session.id] {
                            Label(continued, icon: "arrow.clockwise")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                    }
                    Spacer(minLength: Design.Space.m)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(session.header == nil ? (open ? "Collapse" : "Expand") : "Show Session")
            Button {
                withAnimation(.snappy) { folds.toggle(session.id) }
            } label: {
                Image(icon: "chevron.down")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Palette.secondaryText)
                    .rotationEffect(.degrees(open ? 0 : -90))
                    .frame(width: Design.Control.tap, height: Design.Control.tap)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(open ? "Collapse" : "Expand")
        }
        .padding(.vertical, Design.Space.s)
        .padding(.horizontal, Design.Page.side)
        .contextMenu {
            if let id = session.header?.id {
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
