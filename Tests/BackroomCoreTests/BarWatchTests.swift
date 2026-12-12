import Foundation
import Testing
@testable import BackroomCore

struct BarWatchTests {
    final class Node {
        let name: String
        weak var parent: Node?
        var children: [Node] = []

        init(_ name: String, in parent: Node? = nil) {
            self.name = name
            self.parent = parent
            parent?.children.append(self)
        }
    }

    struct Tree {
        let window = Node("window")
        let host: Node
        let bar: Node
        let content: Node
        let capsule: Node
        let tabBar: Node
        let tabGlass: Node
        let tabIcon: Node

        init() {
            host = Node("host", in: window)
            bar = Node("bar", in: host)
            content = Node("content", in: bar)
            capsule = Node("capsule", in: content)
            tabBar = Node("tabBar", in: window)
            tabGlass = Node("tabGlass", in: tabBar)
            tabIcon = Node("tabIcon", in: tabGlass)
        }

        func watched(capsule: Node?) -> [String] {
            BarWatch.views(bar: bar, capsule: capsule, tabBar: tabBar,
                           parent: { $0.parent }, children: { $0.children }).map(\.name)
        }
    }

    @Test func theCapsuleAndEveryViewUpToTheBarAreWatched() {
        let tree = Tree()
        let watched = tree.watched(capsule: tree.capsule)
        #expect(watched.contains("capsule"), "the row is placed from the capsule glass, so the capsule moving inside a still bar moves the row (review2-2)")
        #expect(watched.contains("content"), "a view between the capsule and the bar can move the capsule too")
        #expect(["bar", "host", "window"].allSatisfy(watched.contains), "the bar and its superviews stay watched")
        #expect(["tabBar", "tabGlass", "tabIcon"].allSatisfy(watched.contains), "the tab bar and its parts stay watched")
        #expect(watched.count == Set(watched).count, "each view is watched once (got \(watched))")
    }

    @Test func aCapsuleOutsideTheBarIsWatchedWithItsOwnChain() {
        let tree = Tree()
        let pane = Node("pane", in: tree.window)
        let moved = Node("movedCapsule", in: pane)
        let watched = tree.watched(capsule: moved)
        #expect(watched.contains("movedCapsule") && watched.contains("pane"), "a capsule lent to the shared glass pane is still followed")
    }

    @Test func withNoCapsuleTheBarAndTabBarAreStillWatched() {
        let tree = Tree()
        let watched = tree.watched(capsule: nil)
        #expect(["bar", "host", "window", "tabBar", "tabGlass", "tabIcon"].allSatisfy(watched.contains))
        #expect(!watched.contains("capsule"), "the bar's own parts are not watched one by one")
    }

    @Test func tabBarPartsStopFourDeep() {
        let tree = Tree()
        var deepest = tree.tabIcon
        for level in 0..<6 { deepest = Node("deep\(level)", in: deepest) }
        let watched = tree.watched(capsule: tree.capsule)
        #expect(watched.contains("deep1") && !watched.contains("deep2"), "the tab bar's parts are watched four levels deep (got \(watched))")
    }

    @Test func aTransformIsAMove() {
        #expect(BarWatch.isMove("position"))
        #expect(BarWatch.isMove("bounds.size"))
        #expect(BarWatch.isMove("transform"), "a capsule that scales or slides by transform moves the row (review2-2)")
        #expect(BarWatch.isMove("transform.scale.x"))
        #expect(!BarWatch.isMove("opacity"), "a fade is not a move to copy")
        #expect(!BarWatch.isMove("cornerRadius"))
    }

    @Test func theLastMoveAmongALayersAnimationsIsTheOneFollowed() {
        #expect(BarWatch.move(among: ["opacity", "position", "bounds.size", "hidden"]) == "bounds.size", "the newest move sets where the bar ends, so the row follows that one (review2-5)")
        #expect(BarWatch.move(among: ["position", "opacity"]) == "position", "a fade after a move does not hide the move")
        #expect(BarWatch.move(among: ["opacity"]) == nil, "a fade alone is no move")
        #expect(BarWatch.move(among: []) == nil)
    }

    private func move(_ key: String, spring: BarWatch.Move.Spring? = nil, curve: BarWatch.Move.Curve? = nil,
                      seconds: Double = 0.3) -> BarWatch.Move {
        BarWatch.Move(key: key, spring: spring, curve: curve, seconds: seconds)
    }

    @Test func theMotionIsReadFromTheNewestMovesRawFacts() {
        let spring = BarWatch.Move.Spring(mass: 1, stiffness: 200, damping: 20, velocity: 0.5)
        let ease = BarWatch.Move.Curve(x1: 0.2, y1: 0.7, x2: 0.6, y2: 0.1)
        #expect(BarWatch.motion(among: [move("position", curve: ease, seconds: 0.4), move("bounds.size", spring: spring, curve: ease)])
                == .spring(mass: 1, stiffness: 200, damping: 20, velocity: 0.5),
                "the newest move sets where the bar ends, and a spring is followed as a spring even with a curve of its own (review c, tests-3)")
        #expect(BarWatch.motion(among: [move("bounds", curve: ease, seconds: 0.4), move("opacity", spring: spring)])
                == .curve(x1: 0.2, y1: 0.7, x2: 0.6, y2: 0.1, seconds: 0.4), "a fade after a move does not take the move's place, and each of the four numbers keeps its place (review M1)")
        #expect(BarWatch.motion(among: [move("opacity", spring: spring)]) == nil, "a fade alone is no move")
        #expect(BarWatch.motion(among: [move("position")]) == nil, "a move with no spring and no curve has nothing to copy")
        #expect(BarWatch.motion(among: []) == nil)
    }

    @Test func theCurveIsBuiltFromTheTimingFunctionsMiddleTwoPointsInTheOrderRead() {
        let points: [[Double]] = [[0, 0], [0.2, 0.7], [0.6, 0.1], [1, 1]]
        #expect(BarWatch.curve(points: points) == BarWatch.Move.Curve(x1: 0.2, y1: 0.7, x2: 0.6, y2: 0.1),
                "a timing function's control points 1 and 2 are the curve; 0 and 3 are its fixed ends (review M1)")
        #expect(BarWatch.curve(points: [[0, 0], [0.2, 0.7], [0.6, 0.1]]) == nil, "a curve read with a point missing is no curve to copy")
        #expect(BarWatch.curve(points: [[0, 0], [0.2], [0.6, 0.1], [1, 1]]) == nil, "a point read with one number is no curve to copy")
        #expect(BarWatch.curve(points: []) == nil, "an animation with no timing function has no curve")
    }

    @Test func aMoveKeepsEveryRawFactTheViewRead() {
        let spring = BarWatch.Move.Spring(mass: 2, stiffness: 300, damping: 25, velocity: 0.75)
        let read = BarWatch.move(key: "position", spring: spring, points: [[0, 0], [0.2, 0.7], [0.6, 0.1], [1, 1]], seconds: 0.45)
        #expect(read == BarWatch.Move(key: "position", spring: spring, curve: BarWatch.Move.Curve(x1: 0.2, y1: 0.7, x2: 0.6, y2: 0.1), seconds: 0.45),
                "the key, the spring, the curve and the length all reach the move unchanged (review M1)")
        #expect(BarWatch.motion(among: [BarWatch.move(key: "bounds", spring: nil, points: [[0, 0], [0.2, 0.7], [0.6, 0.1], [1, 1]], seconds: 0.45)])
                == .curve(x1: 0.2, y1: 0.7, x2: 0.6, y2: 0.1, seconds: 0.45), "a curve read from the layer is followed with its own length")
        #expect(BarWatch.motion(among: [BarWatch.move(key: "bounds", spring: nil, points: [], seconds: 0.45)]) == nil,
                "a move with no timing function and no spring has nothing to copy")
    }

    @Test func aMoveReadFromTheLayerKeepsItsOwnKeySoANewerFadeIsNotFollowed() {
        let slide = BarWatch.move(key: "transform.translation.y", spring: nil, points: [[0, 0], [0.2, 0.7], [0.6, 0.1], [1, 1]], seconds: 0.35)
        let fade = BarWatch.move(key: "opacity", spring: BarWatch.Move.Spring(mass: 1, stiffness: 120, damping: 14, velocity: 0), points: [], seconds: 0.5)
        #expect(slide.key == "transform.translation.y" && fade.key == "opacity", "a move read from the layer keeps the key the layer gave it (review N2)")
        #expect(BarWatch.motion(among: [slide, fade]) == .curve(x1: 0.2, y1: 0.7, x2: 0.6, y2: 0.1, seconds: 0.35),
                "a fade that is newer than the bar's move is not followed: the move it came after is (review N2)")
    }

    @Test func everyPropertyThatCanMoveOrHideTheBarIsWatched() {
        #expect(BarWatch.Fact.allCases.map(\.rawValue) == ["position", "bounds", "transform", "opacity", "hidden"],
                "the row follows the bar moving, scaling or sliding, fading and hiding (review c, guards-3)")
        #expect(BarWatch.Fact.allCases.map(\.rawValue).filter(BarWatch.isMove) == ["position", "bounds", "transform"],
                "the three that move the bar are the moves whose motion the row copies")
    }
}
