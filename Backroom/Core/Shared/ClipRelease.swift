import Foundation

struct ClipRelease<ID: Hashable & Sendable>: Sendable {
    struct Link: Sendable {
        let id: ID
        let clips: Bool
        let isCell: Bool
    }

    private(set) var released: [ID] = []

    mutating func release(up chain: [Link]) -> [ID] {
        guard let cell = chain.firstIndex(where: \.isCell) else { return [] }
        let now = chain[...cell].filter(\.clips).map(\.id)
        for id in now where !released.contains(id) { released.append(id) }
        return now
    }

    mutating func restore() -> [ID] {
        defer { released = [] }
        return released
    }
}
