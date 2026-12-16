import Foundation

enum NoteMorph {
    typealias Point = LoadingRing.Point

    struct Outline: Equatable, Sendable {
        let outer: [Point]
        let inner: [Point]
    }

    static let count = 96
    static let period = 3.2

    static func ring(band: Double) -> Outline {
        Outline(outer: [], inner: [])
    }

    static func wholeNote() -> Outline {
        Outline(outer: [], inner: [])
    }

    static func between(_ from: Outline, _ to: Outline, t: Double) -> Outline {
        from
    }

    static func share(at time: Double) -> Double {
        0
    }

    static func outline(at time: Double, band: Double) -> Outline {
        between(ring(band: band), wholeNote(), t: share(at: time))
    }
}
