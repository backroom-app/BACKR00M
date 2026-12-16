import Foundation

enum ProfileMenuItem: String, CaseIterable, Sendable {
    case share, removeFriend, block, report
}

enum ProfileMenu {
    static func sections(canShare: Bool, friends: Bool) -> [[ProfileMenuItem]] {
        let top: [ProfileMenuItem] = canShare ? [.share] : []
        let person: [ProfileMenuItem] = (friends ? [.removeFriend] : []) + [.block]
        return [top, person, [.report]].filter { !$0.isEmpty }
    }
}

struct BlockedPerson: Decodable, Hashable, Sendable, Identifiable {
    let id: String
    let handle: String?
    let displayName: String?
    let avatarPath: String?

    enum CodingKeys: String, CodingKey {
        case id, handle
        case displayName = "display_name"
        case avatarPath = "avatar_path"
    }

    init(id: String, handle: String? = nil, displayName: String? = nil, avatarPath: String? = nil) {
        self.id = id
        self.handle = handle
        self.displayName = displayName
        self.avatarPath = avatarPath
    }

    var name: String {
        displayName ?? handle.map { "@" + $0 } ?? "Someone"
    }
}

enum SocialBlocks {
    static func hides(person: String, in blocked: [BlockedPerson]) -> Bool {
        let key = person.lowercased()
        return blocked.contains { $0.id.lowercased() == key }
    }

    static func adding(_ person: BlockedPerson, to list: [BlockedPerson]) -> [BlockedPerson] {
        hides(person: person.id, in: list) ? list : [person] + list
    }

    static func removing(_ id: String, from list: [BlockedPerson]) -> [BlockedPerson] {
        list.filter { $0.id.lowercased() != id.lowercased() }
    }
}
