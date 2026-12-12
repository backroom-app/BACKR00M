import Foundation
import Testing
@testable import BackroomCore

struct SheetFitTests {
    let screen = SheetFit.Screen(full: 800, medium: 400)

    @Test func aSheetOpensAtItsContentsHeight() {
        #expect(SheetFit.heights(after: .measuring, need: 300, screen: screen) == .fits(300), "a sheet whose content fits opens at the content's height, with no empty space under it")
        #expect(SheetFit.heights(after: .measuring, need: 88, screen: screen) == .fits(88), "a sheet showing one thing is as short as that thing")
        #expect(SheetFit.heights(after: .measuring, need: 620, screen: screen) == .fits(620), "a card (no list) taller than half the screen that still fits opens at its own height")
        #expect(SheetFit.heights(after: .measuring, need: screen.full, screen: screen) == .fits(screen.full), "content exactly as tall as the screen opens full, with nothing to drag")
    }

    @Test func contentThatDoesNotFitGrows() {
        #expect(SheetFit.heights(after: .measuring, need: 1400, screen: screen) == .grows, "a sheet whose content doesn't fit opens half and can grow to full screen")
        #expect(SheetFit.heights(after: .fits(300), need: 1400, screen: screen) == .grows, "a list that fills in after opening and no longer fits can grow")
        #expect(SheetFit.heights(after: .grows, need: 420, screen: screen) == .fits(420), "a list filtered down to what fits goes back to its content's height")
    }

    @Test func smallChangesDoNotMoveTheSheet() {
        #expect(SheetFit.heights(after: .fits(300), need: 300.4, screen: screen) == .fits(300), "half a point of rounding does not move the sheet")
        #expect(SheetFit.heights(after: .fits(300), need: 299.2, screen: screen) == .fits(300), "a sheet never shrinks by less than a point")
        #expect(SheetFit.heights(after: .measuring, need: 300.2, screen: screen) == .fits(301), "the fitted height is rounded up so the content never needs to scroll")
    }

    @Test func nothingIsDecidedTooEarly() {
        #expect(SheetFit.heights(after: .measuring, need: 0, screen: screen) == .measuring, "nothing is decided before the sheet is laid out")
        #expect(SheetFit.heights(after: .measuring, need: 300, screen: SheetFit.Screen(full: 0, medium: 0)) == .measuring, "nothing is decided before the screen height is known")
        #expect(SheetFit.heights(after: .fits(180), need: nil, screen: screen) == .fits(180), "nothing new to measure leaves the sheet as it is")
    }

    @Test func onlyAGrowingSheetShowsTheDragBar() {
        #expect(SheetFit.Heights.grows.showsDragBar, "a sheet that can grow shows the drag bar")
        #expect(!SheetFit.Heights.fits(300).showsDragBar, "a sheet that fits its content shows no drag bar and cannot be dragged taller")
        #expect(!SheetFit.Heights.measuring.showsDragBar, "no drag bar while measuring")
    }

    @Test func aListIsMeasuredByItsContentNotTheSheet() {
        var fitter = SheetFit.Fitter()
        fitter.list(360, screen: screen)
        fitter.own(400, screen: screen)
        fitter.room(400, screen: screen)
        #expect(fitter.heights == .fits(360), "a list 360 points tall with its top bar makes the sheet 360 points tall, whatever height it was measured at")
        #expect(SheetFit.listNeed(content: CGSize(width: 390, height: 900), insetTop: 100, container: CGSize(width: 390, height: 400)) == 1000, "a list needs its content and its top inset (top bar), never the sheet's current height")
        #expect(SheetFit.listNeed(content: CGSize(width: 1400, height: 180), insetTop: 0, container: CGSize(width: 390, height: 180)) == nil, "a sideways shelf inside the sheet is not the sheet's list")
        #expect(SheetFit.listNeed(content: .zero, insetTop: 0, container: CGSize(width: 390, height: 400)) == nil, "an empty list before it loads says nothing")
    }

    @Test func aListTallerThanHalfOpensHalfAndGrows() {
        var tall = SheetFit.Fitter()
        tall.list(620, screen: screen)
        #expect(tall.heights == .grows, "a list taller than half the screen that still fits opens half and can grow to full screen (owner, Dec 12)")
        tall.list(300, screen: screen)
        #expect(tall.heights == .fits(300), "a list filtered down below half the screen goes back to its content's height")
        var half = SheetFit.Fitter()
        half.list(screen.medium, screen: screen)
        #expect(half.heights == .fits(screen.medium), "a list exactly half the screen tall opens at its own height")
    }

    @Test func aSheetWithNoListFitsWhatItShows() {
        var card = SheetFit.Fitter()
        card.own(180, screen: screen)
        #expect(card.heights == .measuring, "a sheet with no list waits for its room before fitting")
        card.room(400, screen: screen)
        #expect(card.heights == .fits(180), "a sheet with no list is as tall as what it shows")
        card.room(180, screen: screen)
        #expect(card.heights == .fits(180), "a sheet that now fills its room with no list keeps its height")
    }

    @Test func aListAndItsReplyBarFitTogether() {
        var replied = SheetFit.Fitter()
        replied.footer(.measured(80), screen: screen)
        replied.list(300, screen: screen)
        #expect(replied.heights == .fits(380), "a list with a reply bar under it makes the sheet as tall as both, so the list is never cut off")
        var tall = SheetFit.Fitter()
        tall.list(360, screen: screen)
        tall.footer(.measured(80), screen: screen)
        #expect(tall.heights == .grows, "a list and its reply bar together taller than half the screen open half and can grow")
    }

    struct ModelSheet {
        var name: String
        var rows: CGFloat?
        var shown: CGFloat = 0
        var inside: CGFloat
        func own(at height: CGFloat) -> CGFloat { rows == nil ? shown : height - inside }
    }

    enum Callback: CaseIterable { case own, room, list }

    func open(_ sheet: ModelSheet, _ order: [Callback], resizeEachCallback: Bool, screen: SheetFit.Screen) -> (trail: [CGFloat], settled: Bool) {
        let bar: CGFloat = 56, bottom: CGFloat = 34
        var fitter = SheetFit.Fitter()
        var shown = screen.medium
        var trail = [shown]
        func show() {
            switch fitter.heights {
            case .fits(let height): shown = height
            case .grows, .measuring: shown = screen.medium
            }
            trail.append(shown)
        }
        for _ in 0..<30 {
            let laidOut = shown
            let before = fitter.heights
            for callback in order {
                let at = resizeEachCallback ? shown : laidOut
                let was = fitter.heights
                switch callback {
                case .own: fitter.own(sheet.own(at: at), screen: screen)
                case .room: fitter.room(at - sheet.inside, screen: screen)
                case .list:
                    if let rows = sheet.rows {
                        fitter.list(SheetFit.listNeed(content: CGSize(width: 390, height: rows), insetTop: bar,
                                                      container: CGSize(width: 390, height: at + bottom)), screen: screen)
                    }
                }
                if resizeEachCallback, fitter.heights != was { show() }
            }
            if fitter.heights == before { return (trail, true) }
            if !resizeEachCallback { show() }
        }
        return (trail, false)
    }

    @Test func everySheetSettlesInOneStep() {
        let screen = SheetFit.Screen(full: 790, medium: 395)
        let bar: CGFloat = 56
        let sheets = [
            ModelSheet(name: "Song Info (rule around NavigationStack { List })", rows: 520, inside: 0),
            ModelSheet(name: "New Group (rule on the List inside NavigationStack)", rows: 300, inside: bar),
            ModelSheet(name: "short list", rows: 150, inside: 0),
            ModelSheet(name: "long list", rows: 1400, inside: 0),
            ModelSheet(name: "card with no list", rows: nil, shown: 260, inside: 0),
        ]
        let orders: [[Callback]] = [[.own, .room, .list], [.own, .list, .room], [.room, .own, .list],
                                    [.room, .list, .own], [.list, .own, .room], [.list, .room, .own]]
        for sheet in sheets {
            let want = sheet.rows.map { $0 + bar }.map { $0 > screen.medium + 1 ? screen.medium : $0 } ?? sheet.shown
            for order in orders {
                for each in [false, true] {
                    let run = open(sheet, order, resizeEachCallback: each, screen: screen)
                    let how = "\(sheet.name), callbacks \(order)\(each ? ", sheet resized between callbacks" : "")"
                    let trail = run.trail.prefix(12).map { String(Int($0)) }.joined(separator: " -> ")
                    #expect(run.settled, "\(how): the sheet stops resizing instead of measuring itself forever (\(trail))")
                    #expect(run.trail.allSatisfy { $0 > bar + 44 }, "\(how): never shrinks to its top bar (\(trail))")
                    #expect(abs((run.trail.last ?? 0) - want) <= 1, "\(how): opens at \(Int(want)) (\(trail))")
                }
            }
        }
    }
}
