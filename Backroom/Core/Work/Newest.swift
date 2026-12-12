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
