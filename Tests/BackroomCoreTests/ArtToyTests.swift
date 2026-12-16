import Foundation
import Testing
@testable import BackroomCore

struct ArtToyTests {
    let center = CGPoint(x: 127, y: 127)

    func run(_ toy: inout ArtToy, seconds: Double) {
        var left = seconds
        while left > 0 {
            toy.advance(min(left, 1.0 / 60))
            left -= 1.0 / 60
        }
    }

    func flicked(at point: CGPoint, velocity: CGSize, reduceMotion: Bool = false) -> ArtToy {
        var toy = ArtToy()
        toy.hold(at: point, center: center)
        toy.release(at: point, velocity: velocity, center: center, reduceMotion: reduceMotion)
        return toy
    }

    @Test func dragTurnsTheArtWithTheFinger() {
        var toy = ArtToy()
        toy.hold(at: CGPoint(x: 227, y: 127), center: center)
        toy.move(to: CGPoint(x: 127, y: 227), center: center, reduceMotion: false)
        #expect(abs(toy.angle - .pi / 2) < 0.0001, "a quarter turn of the finger around the middle turns the art a quarter turn")
        #expect(!toy.resting, "held art is never at rest")
    }

    @Test func aSidewaysFlickSpinsAndSlowsDown() {
        var toy = flicked(at: CGPoint(x: 227, y: 127), velocity: CGSize(width: 0, height: 800))
        #expect(abs(toy.spin - 8) < 0.0001, "a flick across the edge spins at the edge's speed over its distance from the middle")
        #expect(toy.vx == 0 && toy.vy == 0, "a spin does not move the art")
        let start = toy.spin
        run(&toy, seconds: 0.5)
        #expect(toy.spin > 0 && toy.spin < start, "friction slows the spin without turning it back")
    }

    @Test func aSpinEndsUpright() {
        var toy = flicked(at: CGPoint(x: 227, y: 127), velocity: CGSize(width: 0, height: 1000))
        run(&toy, seconds: 12)
        #expect(toy.resting, "the spin dies out and the art comes to rest")
        #expect(toy.angle == 0 && toy.spin == 0, "it rests upright, as it started")
    }

    @Test func spinsHaveATopSpeed() {
        let toy = flicked(at: CGPoint(x: 147, y: 127), velocity: CGSize(width: 0, height: 5000))
        #expect(toy.spin == ArtToy.maxSpin, "a wild flick near the middle spins no faster than the top speed")
    }

    @Test func aFastThrowFliesAndComesBack() {
        var toy = flicked(at: CGPoint(x: 227, y: 127), velocity: CGSize(width: 4000, height: 300))
        #expect(toy.vx == 4000 && toy.vy == 300, "a throw away from the middle past the fling speed flies with the finger's speed")
        var farthest = 0.0
        for _ in 0..<60 {
            toy.advance(1.0 / 60)
            farthest = max(farthest, hypot(toy.x, toy.y))
        }
        #expect(farthest > 400, "a hard throw takes the art off the screen")
        run(&toy, seconds: 8)
        #expect(toy.resting && toy.x == 0 && toy.y == 0, "it always springs back to its place")
    }

    @Test func aSlowPushIsNotAFling() {
        let toy = flicked(at: CGPoint(x: 227, y: 127), velocity: CGSize(width: ArtToy.flingSpeed - 1, height: 0))
        #expect(toy.vx == 0 && toy.vy == 0, "below the fling speed the art does not fly")
        #expect(toy.spin == 0, "a push straight out from the middle does not spin it")
    }

    @Test func reduceMotionNeverSpinsOrFlies() {
        var toy = ArtToy()
        toy.hold(at: CGPoint(x: 227, y: 127), center: center)
        toy.move(to: CGPoint(x: 127, y: 227), center: center, reduceMotion: true)
        #expect(toy.angle == 0 && toy.x == 0 && toy.y == 0, "with Reduce Motion the art stays put under the finger")
        toy.release(at: CGPoint(x: 127, y: 227), velocity: CGSize(width: 4000, height: 4000), center: center, reduceMotion: true)
        #expect(toy.spin == 0 && toy.vx == 0 && toy.vy == 0, "with Reduce Motion a flick neither spins nor throws")
        #expect(toy.resting, "and nothing is left moving")
    }

    @Test func heldArtWaitsForTheFinger() {
        var toy = ArtToy()
        toy.hold(at: CGPoint(x: 227, y: 127), center: center)
        toy.move(to: CGPoint(x: 247, y: 147), center: center, reduceMotion: false)
        let before = toy
        toy.advance(0.5)
        #expect(toy == before, "time does not move art the finger holds")
        #expect(toy.x > 0 && toy.x < 20, "held art leans after the finger, less than it moves")
    }
}
