#if DEBUG
import SwiftUI

struct FriendListen: Identifiable {
    let person: SocialPerson
    let song: SocialSong
    let source: SongSource
    let minutesAgo: Int
    var comments: [SocialComment] = []
    var id: String { person.id }
}

extension SocialSample {
    static let listens: [FriendListen] = [
        FriendListen(person: sam, song: goldenHour, source: .preview, minutesAgo: 0, comments: [
            SocialComment(person: jordan, text: "this live version > the album one"),
            SocialComment(person: lena, text: "the crowd at 2:10 😭"),
            SocialComment(person: maya, text: "sending this to everyone"),
        ]),
        FriendListen(person: lena, song: paperPlanes, source: .none, minutesAgo: 5),
        FriendListen(person: maya, song: neonExit, source: .library, minutesAgo: 2),
        FriendListen(person: jordan, song: floridaStatic, source: .module("YouTube Music"), minutesAgo: 0),
    ]
}

struct SocialListeningNow: View {
    var body: some View {
        LazyVStack(spacing: 12) {
            ForEach(Array(SocialSample.listens.enumerated()), id: \.element.id) { index, listen in
                FriendListenCard(listen: listen, showsThread: index == 0)
            }
        }
        .padding(.horizontal)
    }
}

struct FriendListenCard: View {
    let listen: FriendListen
    let showsThread: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                SocialAvatar(person: listen.person, size: 30)
                HStack(spacing: 4) {
                    Text(listen.person.name)
                    Text(listen.minutesAgo == 0 ? "· playing" : "· \(listen.minutesAgo) min ago")
                        .foregroundStyle(.secondary)
                }
                .font(.subheadline)
                Spacer()
            }
            HStack(spacing: 12) {
                SocialCover(colors: listen.song.colors)
                VStack(alignment: .leading, spacing: 2) {
                    Text(listen.song.title).font(.body.weight(.semibold)).lineLimit(1)
                    Text("\(listen.song.artist) · \(listen.song.album)")
                        .font(.footnote).foregroundStyle(.secondary).lineLimit(1)
                    Label(sourceLine, systemImage: sourceSymbol)
                        .font(.caption).foregroundStyle(.secondary).lineLimit(1)
                }
                Spacer(minLength: 0)
            }
            HStack(spacing: 8) { actions }
            if showsThread {
                Divider()
                SocialCommentThread(comments: listen.comments,
                                    placeholder: "Comment on \(listen.person.name)'s listen")
            }
        }
        .padding(12)
        .background(Palette.controlBackground, in: RoundedRectangle(cornerRadius: 16))
    }

    private var playable: Bool {
        switch listen.source {
        case .library, .module: true
        case .preview, .none: false
        }
    }

    private var sourceLine: String {
        switch listen.source {
        case .library: "Plays from your library"
        case .module(let name): "Plays from \(name)"
        case .preview: "Not in your library · 30 s preview"
        case .none: "Not in your library · no preview"
        }
    }

    private var sourceSymbol: String {
        switch listen.source {
        case .library: "music.note.house"
        case .module: "square.stack.3d.up"
        case .preview, .none: "nosign"
        }
    }

    @ViewBuilder private var actions: some View {
        if playable {
            Button {} label: { Label("Play", systemImage: "play.fill") }
                .buttonStyle(.universalCompact)
            Button {} label: { Label("Up Next", systemImage: "plus") }
                .buttonStyle(.glassPillCompact)
        } else {
            if case .preview = listen.source {
                Button {} label: { Label("Preview", systemImage: "play.fill") }
                    .buttonStyle(.glassPillCompact)
            }
            Button("Album") {}
                .buttonStyle(.glassPillCompact)
        }
    }
}
#endif
