import SwiftUI

var failures = 0
func expect(_ actual: Int, _ expected: Int, _ name: String) {
    if actual != expected { print("FAIL \(name): got \(actual), expected \(expected)"); failures += 1 }
}
func land(_ index: Int = 1, dragX: CGFloat, velocity: CGFloat = 0) -> Int {
    PageSwipeLanding.target(index: index, count: 4, position: dragX, velocity: velocity, pageWidth: 390)
}
expect(land(dragX: -30, velocity: -900), 2, "a quick short flick left goes to the next page")
expect(land(dragX: 30, velocity: 900), 0, "a quick short flick right goes to the previous page")
expect(land(dragX: -80, velocity: 0), 2, "a slow long drag past the mark goes to the next page")
expect(land(dragX: -30, velocity: -50), 1, "a slow short drag stays")
expect(land(dragX: -80, velocity: 900), 1, "flicking back against the drag stays")
expect(land(3, dragX: -30, velocity: -900), 3, "the last page has nowhere to go")
expect(land(0, dragX: 30, velocity: 900), 0, "the first page has nowhere to go")
expect(land(2, dragX: -55, velocity: -616), 3, "starting a swipe back then flicking the other way goes the way it was flicked")
expect(land(dragX: -20, velocity: 900), 0, "a fast swipe back caught while the page springs back goes to the previous page")
expect(land(dragX: -50, velocity: -900), 2, "a fast swipe on caught while the page springs back goes to the next page")
expect(land(dragX: -40, velocity: 50), 1, "a slow small touch on a page springing back stays")
let t0 = Date()
let settling = PageSlide(from: -80, to: 0, start: t0, landsPage: false)
let live = settling.offset(at: t0.addingTimeInterval(mid(0.05)))
if !(live < -20 && live > -80) { print("FAIL a page springing back is caught where it is: got \(live)"); failures += 1 }
if settling.moving(at: t0.addingTimeInterval(1)) { print("FAIL a finished spring back is not caught"); failures += 1 }
var drag = PageSwipeDrag()
let start = Date()
_ = drag.changed(-20, index: 1, count: 4, now: start)
expect(drag.ended(velocity: -50, index: 1, count: 4, now: start).target, 1, "a slow short drag stays (ping pong setup)")
_ = drag.changed(10, index: 1, count: 4, now: start.addingTimeInterval(mid(0.03)))
if !(drag.dragX < 10) { print("FAIL the next drag starts where the springing page is, not at the finger: dragX \(drag.dragX)"); failures += 1 }
_ = drag.changed(40, index: 1, count: 4, now: start.addingTimeInterval(mid(0.06)))
expect(drag.ended(velocity: 900, index: 1, count: 4, now: start.addingTimeInterval(mid(0.06))).target, 0,
       "ping pong: a fast swipe back while the page springs back lands the previous page")
var forward = PageSwipeDrag()
_ = forward.changed(-30, index: 1, count: 4, now: start)
expect(forward.ended(velocity: -900, index: 1, count: 4, now: start).target, 2, "a flick left lands the next page")
_ = forward.changed(20, index: 1, count: 4, now: start.addingTimeInterval(mid(0.05)))
expect(forward.ended(velocity: 600, index: 1, count: 4, now: start.addingTimeInterval(mid(0.05))).target, 1,
       "ping pong: catching that slide and flicking back keeps the page")
fidget()
func takes(_ vx: CGFloat, _ vy: CGFloat, row: Bool) -> Int {
    PageSwipeStart.pagerTakes(along: vx, across: vy, onRowWithTrailingActions: row) ? 1 : 0
}
expect(takes(-900, 40, row: true), 0, "swiping left on a song row opens the row's actions, not the next page")
expect(takes(900, 40, row: true), 1, "swiping right on a song row turns the page (rows have no left-side actions)")
expect(takes(-900, 40, row: false), 1, "swiping left outside a row turns the page")
expect(takes(100, 900, row: false), 0, "an up-down swipe scrolls instead")
func scrollerTakes(_ vx: CGFloat, offset: CGFloat, content: CGFloat = 900, visible: CGFloat = 390) -> Int {
    PageSwipeStart.innerScrollerTakes(speed: vx, offset: offset, content: content, visible: visible) ? 1 : 0
}
expect(scrollerTakes(-900, offset: 0), 1, "swiping left on the Social notes row scrolls the notes, not the page")
expect(scrollerTakes(900, offset: 200), 1, "swiping right on a notes row scrolled along scrolls it back")
expect(scrollerTakes(900, offset: 0), 0, "swiping right on a notes row at its start turns the page")
expect(scrollerTakes(-900, offset: 510), 0, "swiping left on a notes row at its end turns the page")
expect(scrollerTakes(-900, offset: 0, content: 300), 0, "a row that fits the screen never holds the swipe")
final class Node {
    let parent: Node?
    let isRow: Bool
    let hasActions: Bool
    init(_ parent: Node?, row: Bool = false, actions: Bool = false) { self.parent = parent; isRow = row; hasActions = actions }
}
func onActionRow(_ start: Node, _ top: Node) -> Int {
    PageSwipeStart.onRowWithTrailingActions(start, top: top, parent: { $0.parent },
                                            isRow: { $0.isRow }, hasActions: { $0.hasActions }) ? 1 : 0
}
let pager = Node(nil)
let headerRow = Node(pager, row: true)
let songRow = Node(pager, row: true, actions: true)
expect(onActionRow(Node(Node(headerRow)), pager), 0,
       "the album header and description are list rows without swipe actions: a left swipe there turns the page")
expect(onActionRow(Node(Node(songRow)), pager), 1, "a song row with a delete action keeps the left swipe")
expect(onActionRow(Node(pager), pager), 0, "outside any row the pager takes the swipe")
func edgeDrag(_ dx: CGFloat, index: Int, count: Int) -> CGFloat {
    var drag = PageSwipeDrag()
    drag.pageWidth = 390
    _ = drag.changed(dx, index: index, count: count)
    return drag.dragX
}
expect(edgeDrag(400, index: 0, count: 2) == 0 ? 1 : 0, 1,
       "on the first version a long drag toward no page does not move the page at all")
expect(edgeDrag(-400, index: 1, count: 2) == 0 ? 1 : 0, 1,
       "on the last version a long drag past the end does not move the page at all")
expect(edgeDrag(20, index: 0, count: 2) == 0 ? 1 : 0, 1, "a short drag at the end does not move the page either")
expect(edgeDrag(-200, index: 0, count: 2) == -200 ? 1 : 0, 1, "toward the version that exists the page follows the finger")
expect(CardSwipe.sideways(80, 20) == 80 ? 1 : 0, 1, "a mostly sideways card drag counts toward keep or archive")
expect(CardSwipe.sideways(-90, 60) == -90 ? 1 : 0, 1, "a leftward card drag counts toward archive")
expect(CardSwipe.sideways(70, 200) == 0 ? 1 : 0, 1, "a mostly vertical card drag decides nothing and springs back")
var vertical = PageSwipeDrag()
vertical.pageWidth = 300
_ = vertical.changed(CardSwipe.sideways(70, 200), index: 1, count: 3)
expect(vertical.ended(velocity: CardSwipe.sideways(500, 900), index: 1, count: 3).target, 1,
       "a downward flick with some sideways drift keeps the card where it is")
let upDown = CGPoint(x: 60, y: 900)
expect(PageSwipeStart.pagerTakes(along: PageSwipeStart.along(.vertical, upDown), across: PageSwipeStart.across(.vertical, upDown),
                                 onRowWithTrailingActions: false) ? 1 : 0, 1, "the Social and Inbox pager takes a mostly up-down drag")
expect(PageSwipeStart.pagerTakes(along: PageSwipeStart.along(.vertical, CGPoint(x: 900, y: 60)),
                                 across: PageSwipeStart.across(.vertical, CGPoint(x: 900, y: 60)),
                                 onRowWithTrailingActions: false) ? 1 : 0, 0, "a sideways drag on Social is left to the Library pager")
func listTakes(_ vy: CGFloat, offset: CGFloat, content: CGFloat = 1400) -> Int {
    PageSwipeStart.innerScrollerTakes(speed: vy, offset: offset, content: content, visible: 844, leading: 106, trailing: 90) ? 1 : 0
}
expect(listTakes(900, offset: -106), 0, "pulling down at the top of the Social list moves the pages toward Inbox")
expect(listTakes(900, offset: 300), 1, "pulling down on a Social list scrolled along scrolls the list")
expect(listTakes(-900, offset: 1400 + 90 - 844), 0, "pushing up at the bottom of Inbox moves the pages back to Social")
expect(listTakes(-900, offset: 200), 1, "pushing up in the middle of Inbox scrolls Inbox")
expect(listTakes(-900, offset: -106, content: 500), 0, "an Inbox shorter than the screen goes back to Social from anywhere")
expect(PageSwipeStart.hasPage(toward: 900, index: 1, count: 2) ? 1 : 0, 1, "pulling down on Social has Inbox above it")
expect(PageSwipeStart.hasPage(toward: 900, index: 0, count: 2) ? 1 : 0, 0,
       "pulling down at the top of Inbox has no page above, so the Inbox list bounces as usual")
expect(PageSwipeStart.hasPage(toward: -900, index: 1, count: 2) ? 1 : 0, 0,
       "pushing up at the bottom of Social has no page below, so the Social list bounces as usual")
expect(PageSwipeStart.hasPage(toward: -900, index: 0, count: 2) ? 1 : 0, 1, "pushing up on Inbox has Social below it")
func upDownLanding(_ index: Int, dy: CGFloat, vy: CGFloat) -> Int {
    var drag = PageSwipeDrag()
    drag.pageWidth = 1040
    _ = drag.changed(dy, index: index, count: 2)
    return drag.ended(velocity: vy, index: index, count: 2).target
}
expect(upDownLanding(1, dy: 40, vy: 900), 0, "a short quick flick down on Social opens Inbox")
expect(upDownLanding(1, dy: 300, vy: 0), 0, "a slow long pull down on Social opens Inbox")
expect(upDownLanding(1, dy: 60, vy: 40), 1, "a slow short pull down on Social springs back")
expect(upDownLanding(1, dy: 300, vy: -600), 1, "pulling down and flicking back up stays on Social")
expect(upDownLanding(1, dy: -300, vy: -900), 1, "pushing up on Social: there is no page below it")
expect(upDownLanding(0, dy: -40, vy: -900), 1, "a short quick flick up on Inbox goes back to Social")
caughtWhereSeen()
releaseIsSeamless()
flickCarriesSpeed()
if failures > 0 { exit(1) }
print("page-swipe: ok")
