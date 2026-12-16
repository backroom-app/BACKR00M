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

    @Test func aFadeOrHideIsFollowedButNotOtherAnimations() {
        #expect(BarWatch.isFollowed("position") && BarWatch.isFollowed("transform.scale.x") && BarWatch.isFollowed("bounds.size"))
        #expect(BarWatch.isFollowed("opacity"), "a fading bar changes whether the row sits on it, so its frames are read too")
        #expect(BarWatch.isFollowed("hidden"))
        #expect(!BarWatch.isFollowed("cornerRadius") && !BarWatch.isFollowed("filters.gaussianBlur.inputRadius"),
                "the glass's own effects never keep the frame reader running")
    }

    @Test func theReaderRunsWhileTheBarAnimatesAndStopsOnTheFirstStillFrameAfter() {
        var quiet = BarTrack()
        let unmoved = quiet.keepsTicking(animating: [], changed: false)
        #expect(!unmoved, "a layer change that UIKit made without animation and that moved nothing stops the reader at once")
        var track = BarTrack()
        let moving = track.keepsTicking(animating: ["position"], changed: true)
        #expect(moving, "while the bar's move runs, every frame is read (owner, Dec 16: the dots overlap the music bar)")
        let turning = track.keepsTicking(animating: ["position"], changed: false)
        #expect(turning, "a still frame inside a running move does not stop the reader (a spring at its turn)")
        let landing = track.keepsTicking(animating: [], changed: true)
        #expect(landing, "the frame the move ends on is read, and one more after it")
        let landed = track.keepsTicking(animating: [], changed: false)
        #expect(!landed, "once the bar holds still with nothing running, the reader stops: steady state is never polled")
    }

    @Test func aMoveThatMovesNothingStopsTheReaderAfterHalfASecond() {
        var track = BarTrack()
        var ticks = 1
        while track.keepsTicking(animating: ["transform"], changed: false), ticks < 1000 { ticks += 1 }
        #expect(ticks == BarTrack.stillFrames, "an animation on a watched layer that never moves the lane stops the reader after \(BarTrack.stillFrames) still frames (got \(ticks))")
        let restarted = track.keepsTicking(animating: ["transform"], changed: true)
        #expect(restarted && track.still == 0, "a change starts the count again")
        var glass = BarTrack()
        let effect = glass.keepsTicking(animating: ["cornerRadius"], changed: false)
        #expect(!effect, "an animation the bar's place does not follow never keeps the reader running")
    }

    @Test func everyPropertyThatCanMoveOrHideTheBarIsWatched() {
        #expect(BarWatch.Fact.allCases.map(\.rawValue) == ["position", "bounds", "transform", "opacity", "hidden"],
                "the row follows the bar moving, scaling or sliding, fading and hiding (review c, guards-3)")
        #expect(BarWatch.Fact.allCases.map(\.rawValue).filter(BarWatch.isMove) == ["position", "bounds", "transform"],
                "the three that move the bar are its moves")
    }
}
