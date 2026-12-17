import Foundation

struct NewestAnswer: Equatable, Sendable {
    struct Ticket: Equatable, Sendable {
        fileprivate let owner: UUID
        fileprivate let turn: UInt64
    }

    private let owner = UUID()
    private var turn: UInt64 = 0

    var latest: Ticket { Ticket(owner: owner, turn: turn) }

    @discardableResult
    mutating func next() -> Ticket {
        turn &+= 1
        return latest
    }

    func holds(_ ticket: Ticket?) -> Bool {
        guard let ticket else { return false }
        return ticket.owner == owner && ticket.turn == turn
    }
}

struct NewestAnswerByKey<Key: Hashable & Sendable>: Sendable {
    struct Ticket: Equatable, Sendable {
        fileprivate let owner: UUID
        fileprivate let key: Key
        fileprivate let turn: UInt64
    }

    private let owner = UUID()
    private var turn: UInt64 = 0
    private var turns: [Key: UInt64] = [:]

    func latest(_ key: Key) -> Ticket? {
        turns[key].map { Ticket(owner: owner, key: key, turn: $0) }
    }

    @discardableResult
    mutating func next(_ key: Key) -> Ticket {
        turn &+= 1
        turns[key] = turn
        return Ticket(owner: owner, key: key, turn: turn)
    }

    func holds(_ ticket: Ticket?) -> Bool {
        guard let ticket, ticket.owner == owner else { return false }
        return turns[ticket.key] == ticket.turn
    }

    mutating func forget(_ key: Key) {
        turns[key] = nil
    }
}
