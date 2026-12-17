#if DEBUG
import SwiftUI

@MainActor
enum SocialChats {
    static func thread(with person: SocialPerson) async -> [SocialMessage]? {
        let account = CreateService.shared
        guard let me = account.socialUserID, let friend = person.live?.id,
              let rows = try? await account.chatRows(with: friend) else { return nil }
        let lines = ChatThreads.lines(rows, me: me, with: friend, now: Date(), calendar: .current)
        let items = await songs(Set(lines.compactMap { $0.kind == .song ? $0.songID : nil }))
        return lines.map { message($0, person: person, items: items) }
    }

    static func list() async -> [SocialChatSummary]? {
        let account = CreateService.shared
        guard let me = account.socialUserID, let rows = try? await account.chatRows() else { return nil }
        let ids = ChatThreads.people(rows, me: me)
        guard let found = try? await (ids.isEmpty ? [] : account.people(ids: ids)) else { return nil }
        let people = Dictionary(found.map { ($0.id.lowercased(), person($0)) }, uniquingKeysWith: { first, _ in first })
        return ChatThreads.summaries(rows, me: me, now: Date(), calendar: .current).compactMap { chat in
            guard let person = people[chat.person] else { return nil }
            return SocialChatSummary(person: person, preview: chat.preview, time: chat.time)
        }
    }

    static func person(_ live: SocialFriends.Person) -> SocialPerson {
        SocialPerson(name: live.name, color: ProfileColor.of(live.id).color, live: live, avatarPath: live.avatarPath)
    }

    @discardableResult
    static func send(_ message: ChatOutgoing?) async -> Bool {
        guard let message else { return false }
        do {
            try await CreateService.shared.send(message)
            return true
        } catch {
            if let notice = Notice.error(error) { Toast.show(notice) }
            return false
        }
    }

    static func song(_ item: MediaItem) -> ChatSong {
        ChatSong(title: item.title, artist: item.artistName, id: ShareKit.catalogID(item))
    }

    static func message(_ line: ChatLine, person: SocialPerson, items: [String: MediaItem]) -> SocialMessage {
        var message = SocialMessage(fromMe: line.fromMe, text: line.text, time: line.time, day: line.day)
        message.id = "m\(line.id)"
        let shared = line.songTitle.flatMap { title in
            line.songArtist.map { SocialSong(SocialFriends.Song(title: title, artist: $0)) }
        }
        switch line.kind {
        case .text:
            break
        case .song:
            if let id = line.songID, let item = items[id] {
                message.song = item
            } else {
                message.repliedTo = shared
                message.caption = shared?.artist
            }
        case .reply:
            message.repliedTo = shared
            if !line.fromMe { message.caption = "Replied to your listen" }
        case .reaction:
            message.repliedTo = shared
            message.caption = line.fromMe ? "You reacted to \(person.firstName)’s listen" : "Reacted to your listen"
        }
        return message
    }

    private static func songs(_ ids: Set<String>) async -> [String: MediaItem] {
        await withTaskGroup(of: (String, MediaItem?).self) { group in
            for id in ids.prefix(20) {
                group.addTask { (id, await ITunesProvider.song(id: id)) }
            }
            var found: [String: MediaItem] = [:]
            for await (id, item) in group {
                if let item { found[id] = item }
            }
            return found
        }
    }
}
#endif
