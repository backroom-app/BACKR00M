import Foundation
import Testing
@testable import BackroomCore

struct ClipReleaseTests {
    private typealias Link = ClipRelease<String>.Link

    private let row: [Link] = [
        Link(id: "host", clips: false, isCell: false),
        Link(id: "content", clips: true, isCell: false),
        Link(id: "cell", clips: true, isCell: true),
        Link(id: "list", clips: true, isCell: false),
    ]

    @Test func onlyViewsThatClipUpToTheCell() {
        var release = ClipRelease<String>()
        #expect(release.release(up: row) == ["content", "cell"], "the swell shows past the views that clip it, never past the list itself")
        #expect(release.release(up: [Link(id: "screen", clips: true, isCell: false)]) == [], "outside a list cell nothing is touched")
    }

    @Test func aRowThatLeavesPutsTheClippingBack() {
        var release = ClipRelease<String>()
        _ = release.release(up: row)
        #expect(release.restore() == ["content", "cell"], "a cell reused for a boxed row gets its clipping back, or its rounded corners turn square (review P4)")
        #expect(release.restore() == [], "put back once")
    }

    @Test func clippingTurnedBackOnIsReleasedAgainAndPutBackOnce() {
        var release = ClipRelease<String>()
        _ = release.release(up: row)
        let again = [Link(id: "content", clips: false, isCell: false), Link(id: "cell", clips: true, isCell: true)]
        #expect(release.release(up: again) == ["cell"], "the list clipped the cell again: let the swell show again")
        #expect(release.restore() == ["content", "cell"], "each view is put back once")
    }

    private final class Node {
        let name: String
        var clips: Bool
        let isCell: Bool
        let parent: Node?

        init(_ name: String, clips: Bool, isCell: Bool = false, parent: Node?) {
            self.name = name
            self.clips = clips
            self.isCell = isCell
            self.parent = parent
        }
    }

    private struct Tree {
        let list = Node("list", clips: true, parent: nil)
        let cell: Node
        let content: Node
        let host: Node

        init() {
            cell = Node("cell", clips: true, isCell: true, parent: list)
            content = Node("content", clips: true, parent: cell)
            host = Node("host", clips: false, parent: content)
        }

        var all: [Node] { [host, content, cell, list] }
    }

    private func link(_ node: Node) -> Link { Link(id: node.name, clips: node.clips, isCell: node.isCell) }

    @Test func theChainRunsFromTheRowUpToTheTop() {
        let tree = Tree()
        #expect(ClipRelease<String>.chain(from: tree.host, parent: \.parent).map(\.name) == ["host", "content", "cell", "list"], "every view the row sits in, nearest first (review2-5)")
        #expect(ClipRelease<String>.chain(from: nil as Node?, parent: \.parent).isEmpty, "a row with no parent has nothing to unclip")
    }

    @Test func releasingTurnsClippingOffUpToTheCellAndPuttingBackTurnsItOn() {
        let tree = Tree()
        var release = ClipRelease<String>()
        let chain = ClipRelease<String>.chain(from: tree.host, parent: \.parent)
        let unclipped = release.release(up: chain, link: link, unclip: { $0.clips = false })
        #expect(unclipped.map(\.name) == ["content", "cell"], "the views it unclipped are handed back to be held")
        #expect(!tree.content.clips && !tree.cell.clips, "the swell shows past the views that clipped it")
        #expect(tree.list.clips, "never past the list itself")
        release.putBack(unclipped, id: \.name, clip: { $0.clips = true })
        #expect(tree.content.clips && tree.cell.clips, "a row that leaves puts the clipping back, or a reused cell keeps square corners (review P4, review2-5)")
        #expect(!tree.host.clips, "a view that never clipped is left alone")
    }

    @Test func puttingBackTouchesOnlyWhatWasReleasedAndOnlyOnce() {
        let tree = Tree()
        var release = ClipRelease<String>()
        _ = release.release(up: ClipRelease<String>.chain(from: tree.host, parent: \.parent), link: link, unclip: { $0.clips = false })
        var clipped: [String] = []
        release.putBack(tree.all, id: \.name, clip: { clipped.append($0.name) })
        #expect(clipped == ["content", "cell"], "only the views it unclipped get their clipping back (review2-5)")
        clipped = []
        release.putBack(tree.all, id: \.name, clip: { clipped.append($0.name) })
        #expect(clipped.isEmpty, "put back once")
    }

    private func newHold() -> ClipHold<Node> { ClipHold(clips: \.clips, parent: \.parent, isCell: \.isCell) }

    @Test func theHoldTurnsClippingOffAndBackOnFromOneKeyPath() {
        let tree = Tree()
        var hold = newHold()
        #expect(hold.unclip(from: tree.host).map(\.name) == ["content", "cell"], "it unclips from the row up to the cell (review c, tests-4)")
        #expect(!tree.content.clips && !tree.cell.clips && tree.list.clips && !tree.host.clips, "the swell shows past the cell, never past the list")
        hold.putBack()
        #expect(tree.content.clips && tree.cell.clips, "the row leaving puts the clipping back, or a reused cell keeps square corners")
        #expect(!tree.host.clips, "a view that never clipped is left alone")
    }

    @Test func theHoldPutsBackOnceAndKeepsViewsHeldAcrossLayouts() {
        let tree = Tree()
        var hold = newHold()
        _ = hold.unclip(from: tree.host)
        tree.cell.clips = true
        #expect(hold.unclip(from: tree.host).map(\.name) == ["cell"], "the list clipped the cell again: unclip it again")
        hold.putBack()
        #expect(tree.content.clips && tree.cell.clips, "views unclipped in an earlier layout are put back too")
        tree.content.clips = false
        hold.putBack()
        #expect(!tree.content.clips, "put back once")
        var none = newHold()
        #expect(none.unclip(from: nil).isEmpty, "a row with no parent touches nothing")
    }

    @Test func theRowsOwnParentIsUnclippedWhenItClips() {
        let tree = Tree()
        tree.host.clips = true
        var hold = newHold()
        #expect(hold.unclip(from: tree.host).map(\.name) == ["host", "content", "cell"],
                "the view the row sits in is the first that can cut off the swell (review M7, c1)")
        hold.putBack()
        #expect(tree.host.clips, "and it gets its clipping back")
    }

    @Test func theHoldKeepsNoViewAlive() {
        weak var cell: Node?
        weak var content: Node?
        var hold = newHold()
        do {
            let tree = Tree()
            cell = tree.cell
            content = tree.content
            _ = hold.unclip(from: tree.host)
        }
        #expect(cell == nil && content == nil, "a row that is gone keeps no list cell alive (review M7, c3)")
        hold.putBack()
    }

    @Test func leavingTheWindowPutsTheClippingBackAndJoiningOneUnclipsTheNewChain() {
        let old = Tree()
        var hold = newHold()
        _ = hold.unclip(from: old.host)
        #expect(hold.moved(inWindow: false, from: old.host).isEmpty, "a row leaving the window unclips nothing")
        #expect(old.content.clips && old.cell.clips, "and puts the clipping back, or a reused cell keeps square corners (review P4, review M7)")
        _ = hold.unclip(from: old.host)
        let new = Tree()
        #expect(hold.moved(inWindow: true, from: new.host).map(\.name) == ["content", "cell"], "a row moved into a window unclips its new cell")
        #expect(old.content.clips && old.cell.clips, "and gives the cell it left its clipping back")
        #expect(!new.content.clips && !new.cell.clips)
    }
}
