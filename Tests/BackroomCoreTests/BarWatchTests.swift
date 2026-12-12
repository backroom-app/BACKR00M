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
}
