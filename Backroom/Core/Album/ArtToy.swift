import Foundation

struct ArtToy: Equatable, Sendable {
    var angle: Double = 0
    var spin: Double = 0
    var x: Double = 0
    var y: Double = 0
    var vx: Double = 0
    var vy: Double = 0
    private(set) var held = false

    static let flingSpeed: Double = 1100
    static let maxSpin: Double = 40

    var resting: Bool { true }

    mutating func hold(at point: CGPoint, center: CGPoint) {}

    mutating func move(to point: CGPoint, center: CGPoint, reduceMotion: Bool) {}

    mutating func release(at point: CGPoint, velocity: CGSize, center: CGPoint, reduceMotion: Bool) {}

    mutating func advance(_ seconds: Double) {}
}
