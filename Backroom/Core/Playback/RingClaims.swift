import Foundation

struct RingClaims: Equatable, Sendable {
    enum Place: Int, Equatable, Sendable {
        case bar
        case row
    }

    private struct Claim: Equatable, Sendable {
        let id: Int
        let place: Place
    }

    private var held: [Claim] = []

    var rows: Int {
        held.filter { $0.place == .row }.count
    }

    mutating func claim(_ id: Int, at place: Place) {
        held.removeAll { $0.id == id }
        held.append(Claim(id: id, place: place))
    }

    mutating func release(_ id: Int) {
        held.removeAll { $0.id == id }
    }

    func shows(_ id: Int) -> Bool {
        let owner = held.first { $0.place == .row } ?? held.first
        return owner?.id == id
    }
}
