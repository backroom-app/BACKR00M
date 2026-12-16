#if DEBUG
import SwiftUI

struct InboxNoticeRows<Reactions: View>: View {
    @ViewBuilder let reactions: (SocialReactionDay) -> Reactions
    @ObservedObject private var account = CreateService.shared
    @State private var live: [LiveDay]?

    struct LiveDay: Identifiable {
        let title: String
        let reactions: [SocialReaction]
        let friends: [(notice: InboxNotice, person: SocialPerson)]
        var id: String { title }
    }

    var body: some View {
        Group {
            if let live {
                ForEach(live) { day in
                    header(day.title)
                    ForEach(day.friends, id: \.notice.id) { row in
                        InboxFriendRow(notice: row.notice, person: row.person)
                    }
                    reactions(SocialReactionDay(title: day.title, reactions: day.reactions))
                }
            } else {
                ForEach(SocialSample.reactionDays) { day in
                    header(day.title)
                    reactions(day)
                }
            }
        }
        .task(id: account.socialUserID) { await load() }
    }

    private func header(_ title: String) -> some View {
        Text(title)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Palette.secondaryText)
            .padding(.horizontal, TileGrid.inset)
            .padding(.top, Design.Space.xl)
            .padding(.bottom, Design.Space.xs)
    }

    private func load() async {
        guard account.socialUserID != nil,
              let notices = try? await account.inboxNotices(),
              let found = try? await account.people(ids: InboxNotices.people(notices)),
              !Task.isCancelled else {
            live = nil
            return
        }
        var people: [String: SocialPerson] = [:]
        for person in found {
            people[person.id.lowercased()] = SocialPerson(name: person.name, color: ProfileColor.of(person.id).color,
                                                          live: person, avatarPath: person.avatarPath)
        }
        let now = Date()
        live = InboxNotices.days(notices, now: now, calendar: .current).map { day in
            let shown = day.notices.compactMap { notice in people[notice.person.lowercased()].map { (notice, $0) } }
            return LiveDay(
                title: day.title,
                reactions: shown.compactMap { notice, person in
                    guard notice.kind == .reaction, let stamp = notice.stamp,
                          let title = notice.songTitle, let artist = notice.songArtist else { return nil }
                    return SocialReaction(person: person, song: SocialSong(SocialFriends.Song(title: title, artist: artist)),
                                          stamp: stamp, time: InboxNotices.age(notice.at, now: now, calendar: .current))
                },
                friends: shown.filter { $0.0.kind != .reaction }.map { (notice: $0.0, person: $0.1) })
        }
        try? await account.inboxSeen(InboxNotices.unseen(notices))
    }
}

struct InboxFriendRow: View {
    let notice: InboxNotice
    let person: SocialPerson
    @State private var anchor = "inbox-friend-" + UUID().uuidString

    var body: some View {
        HStack(spacing: Design.Space.l) {
            SocialAvatar(person: person, side: Design.Social.noticeAvatar)
                .opensProfile(person, anchor: anchor)
            VStack(alignment: .leading, spacing: Design.Space.xxs) {
                (Text(person.firstName).bold() + Text(" " + InboxNotices.verb(notice.kind)))
                    .font(.body)
                    .foregroundStyle(.white)
                Text(InboxNotices.age(notice.at, now: Date(), calendar: .current))
                    .font(.footnote)
                    .foregroundStyle(Palette.secondaryText)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, TileGrid.inset)
        .padding(.vertical, Design.Space.m)
        .opacity(notice.seen ? 0.7 : 1)
        .contentShape(Rectangle())
        .opensProfile(person, zoomsFromHere: false, anchor: anchor)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}
#endif
