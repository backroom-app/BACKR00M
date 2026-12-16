#if DEBUG
import SwiftUI

struct CommentNoticeRows: View {
    @State private var notices: [CommentNotice] = []

    var body: some View {
        Group {
            if !notices.isEmpty {
                Text("Comments")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Palette.secondaryText)
                    .padding(.horizontal, TileGrid.inset)
                    .padding(.top, Design.Space.xl)
                    .padding(.bottom, Design.Space.xs)
                ForEach(notices) { notice in
                    CommentNoticeRow(notice: notice)
                }
            }
        }
        .task { await load() }
    }

    private func load() async {
        let service = CommentsService.shared
        guard service.isSignedIn else {
            notices = CommentNoticeSamples.rows
            return
        }
        guard let rows = try? await service.notices() else {
            notices = CommentNoticeSamples.rows
            return
        }
        notices = rows
        await service.seen(rows.filter { !$0.seen }.map(\.id))
    }
}

struct CommentNoticeRow: View {
    let notice: CommentNotice

    var body: some View {
        HStack(alignment: .top, spacing: Design.Space.l) {
            InitialPicture(name: notice.actor, fill: SongCommentAvatar.color(for: notice.actor), side: Design.Social.noticeAvatar)
            VStack(alignment: .leading, spacing: Design.Space.xxs) {
                (Text(InboxGroups.names(notice.actor, others: notice.others)).bold()
                    + Text(" " + CommentNoticeText.verb(notice.kind)))
                    .font(.body)
                    .foregroundStyle(.white)
                Text(detail)
                    .font(.footnote)
                    .foregroundStyle(Palette.secondaryText)
                    .lineLimit(2)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, TileGrid.inset)
        .padding(.vertical, Design.Space.m)
        .opacity(notice.seen ? 0.7 : 1)
        .accessibilityElement(children: .combine)
    }

    private var detail: String {
        let song = "\(notice.songTitle) · \(notice.songArtist)"
        guard let body = notice.body?.trimmingCharacters(in: .whitespacesAndNewlines), !body.isEmpty else { return song }
        return "“\(body)” · \(song)"
    }
}

enum CommentNoticeSamples {
    static let rows: [CommentNotice] = [
        CommentNotice(id: -1, kind: .like, commentID: "s1", songID: "sample", songTitle: "Saturn", songArtist: "SZA",
                      body: "this should've made the album", actorHandle: "maya", actorName: nil, others: 199,
                      createdAt: "2026-12-15T10:00:00Z", seen: false),
        CommentNotice(id: -2, kind: .reply, commentID: "s1", songID: "sample", songTitle: "Saturn", songArtist: "SZA",
                      body: "it was on the first tracklist for months", actorHandle: "deadwax", actorName: nil, others: 2,
                      createdAt: "2026-12-15T09:00:00Z", seen: false),
        CommentNotice(id: -3, kind: .mention, commentID: "s4", songID: "sample", songTitle: "Good Luck, Babe!",
                      songArtist: "Chappell Roan", body: "you can hear the room mic bleed in", actorHandle: "kitefield",
                      actorName: nil, others: 0, createdAt: "2026-12-14T21:00:00Z", seen: true)
    ]
}
#endif
