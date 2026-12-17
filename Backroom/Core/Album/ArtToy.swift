#if canImport(CoreGraphics)
import CoreGraphics
#endif
import Foundation

struct ArtToy: Equatable, Sendable {
    var angle: Double = 0
    var spin: Double = 0
    var x: Double = 0
    var y: Double = 0
    var vx: Double = 0
    var vy: Double = 0
    private(set) var held = false
    private var fingerAngle: Double?
    private var grabbed: CGPoint = .zero
    private var upright: Double?

    static let flingSpeed: Double = 1100
    static let maxSpin: Double = 40
    static let lean: Double = 0.35
    static let friction: Double = 0.9
    static let catchSpeed: Double = 1.5
    static let nearMiddle: Double = 20
    static let homeStiffness: Double = 8
    static let homeDamping: Double = 2 * 0.55 * homeStiffness.squareRoot()
    static let uprightStiffness: Double = 40
    static let uprightDamping: Double = 2 * 0.8 * uprightStiffness.squareRoot()
    static let tick: Double = 1.0 / 240
    static let longestFrame: Double = 0.1

    var resting: Bool {
        !held && x == 0 && y == 0 && vx == 0 && vy == 0 && angle == 0 && spin == 0
    }

    mutating func hold(at point: CGPoint, center: CGPoint) {
        held = true
        spin = 0
        vx = 0
        vy = 0
        upright = nil
        grabbed = point
        fingerAngle = Self.bearing(point, center)
    }

    mutating func move(to point: CGPoint, center: CGPoint, reduceMotion: Bool) {
        guard held, !reduceMotion else { return }
        let now = Self.bearing(point, center)
        if let before = fingerAngle, let now {
            angle += remainder(now - before, 2 * .pi)
        }
        if now != nil { fingerAngle = now }
        x = Double(point.x - grabbed.x) * Self.lean
        y = Double(point.y - grabbed.y) * Self.lean
    }

    mutating func release(at point: CGPoint, velocity: CGSize, center: CGPoint, reduceMotion: Bool) {
        held = false
        fingerAngle = nil
        upright = nil
        guard !reduceMotion else {
            spin = 0
            vx = 0
            vy = 0
            settle()
            return
        }
        let rx = Double(point.x - center.x), ry = Double(point.y - center.y)
        let wx = Double(velocity.width), wy = Double(velocity.height)
        let distance = max(hypot(rx, ry), Self.nearMiddle)
        let outward = (rx * wx + ry * wy) / distance
        let across = (rx * wy - ry * wx) / distance
        if hypot(wx, wy) >= Self.flingSpeed, abs(outward) >= abs(across) {
            vx = wx
            vy = wy
        } else {
            spin = min(max(across / distance, -Self.maxSpin), Self.maxSpin)
        }
        settle()
    }

    mutating func advance(_ seconds: Double) {
        guard !held, seconds > 0 else { return }
        var left = min(seconds, Self.longestFrame)
        while left > 0 {
            let step = min(left, Self.tick)
            tick(step)
            left -= step
        }
        settle()
    }

    private mutating func tick(_ step: Double) {
        vx += (-Self.homeStiffness * x - Self.homeDamping * vx) * step
        vy += (-Self.homeStiffness * y - Self.homeDamping * vy) * step
        x += vx * step
        y += vy * step
        if upright == nil, abs(spin) > Self.catchSpeed {
            spin *= exp(-Self.friction * step)
        } else {
            let target = upright ?? (angle / (2 * .pi)).rounded() * 2 * .pi
            upright = target
            spin += (-Self.uprightStiffness * (angle - target) - Self.uprightDamping * spin) * step
        }
        angle += spin * step
    }

    private mutating func settle() {
        if hypot(x, y) < 0.5, hypot(vx, vy) < 5 {
            x = 0
            y = 0
            vx = 0
            vy = 0
        }
        let target = upright ?? (angle / (2 * .pi)).rounded() * 2 * .pi
        if abs(spin) < 0.05, abs(angle - target) < 0.002 {
            angle = 0
            spin = 0
            upright = nil
        }
    }

    private static func bearing(_ point: CGPoint, _ center: CGPoint) -> Double? {
        let dx = Double(point.x - center.x), dy = Double(point.y - center.y)
        guard hypot(dx, dy) >= nearMiddle else { return nil }
        return atan2(dy, dx)
    }
}
