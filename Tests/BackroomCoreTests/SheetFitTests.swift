import Foundation
import Testing
@testable import BackroomCore

struct SheetFitTests {
    let screen = SheetFit.Screen(full: 793, medium: 426)

    @Test func aSheetOpensAtItsContentsHeight() {
        #expect(SheetFit.heights(after: .measuring, need: 300, list: false, screen: screen) == .fits(300), "a sheet whose content fits opens at the content's height, with no empty space under it")
        #expect(SheetFit.heights(after: .measuring, need: 88, list: false, screen: screen) == .fits(88), "a sheet showing one thing is as short as that thing")
        #expect(SheetFit.heights(after: .measuring, need: 620, list: false, screen: screen) == .fits(620), "a card (no list) taller than half the screen that still fits opens at its own height")
        #expect(SheetFit.heights(after: .measuring, need: screen.full, list: false, screen: screen) == .fits(screen.full), "content exactly as tall as the screen opens full, with nothing to drag")
        #expect(SheetFit.heights(after: .measuring, need: screen.full + 2, list: false, screen: screen) == .grows, "content two points taller than the screen opens half and can grow")
    }

    @Test func oneRuleDecidesWhenAListGrows() {
        #expect(SheetFit.heights(after: .measuring, need: 410, list: true, screen: screen) == .fits(410), "a list shorter than the system's half height opens at its own height, never at a half height taller than the list")
        #expect(SheetFit.heights(after: .measuring, need: screen.medium + 1, list: true, screen: screen) == .fits(screen.medium + 1), "a list within a point of half height still fits")
        #expect(SheetFit.heights(after: .measuring, need: screen.medium + 14, list: true, screen: screen) == .grows, "a list taller than the system's half height opens half and can grow to full screen (owner, Dec 12)")
        #expect(SheetFit.heights(after: .measuring, need: screen.medium + 14, list: false, screen: screen) == .fits(screen.medium + 14), "a card (no list) of the same height opens at its own height")
        var fitter = SheetFit.Fitter()
        fitter.list(410, screen: screen)
        #expect(fitter.heights == .fits(410), "the sheet's list is decided by the same rule: a 410 point list on a phone whose half height is 426 opens at 410")
    }

    @Test func contentThatDoesNotFitGrows() {
        #expect(SheetFit.heights(after: .measuring, need: 1400, list: false, screen: screen) == .grows, "a sheet whose content doesn't fit opens half and can grow to full screen")
        #expect(SheetFit.heights(after: .fits(300), need: 1400, list: false, screen: screen) == .grows, "a list that fills in after opening and no longer fits can grow")
        #expect(SheetFit.heights(after: .grows, need: 420, list: false, screen: screen) == .fits(420), "a list filtered down to what fits goes back to its content's height")
    }

    @Test func smallChangesDoNotMoveTheSheet() {
        #expect(SheetFit.heights(after: .fits(300), need: 300.4, list: false, screen: screen) == .fits(300), "half a point of rounding does not move the sheet")
        #expect(SheetFit.heights(after: .fits(300), need: 302, list: false, screen: screen) == .fits(302), "content two points taller is a real change: the sheet grows to it (review2-6)")
        #expect(SheetFit.heights(after: .fits(300), need: 299.2, list: false, screen: screen) == .fits(300), "a sheet never shrinks by less than a point")
        #expect(SheetFit.heights(after: .measuring, need: 300.2, list: false, screen: screen) == .fits(301), "the fitted height is rounded up so the content never needs to scroll")
    }

    @Test func nothingIsDecidedTooEarly() {
        #expect(SheetFit.heights(after: .measuring, need: 0, list: false, screen: screen) == .measuring, "nothing is decided before the sheet is laid out")
        #expect(SheetFit.heights(after: .measuring, need: 300, list: false, screen: SheetFit.Screen(full: 0, medium: 0)) == .measuring, "nothing is decided before the screen height is known")
        #expect(SheetFit.heights(after: .fits(180), need: nil, list: false, screen: screen) == .fits(180), "nothing new to measure leaves the sheet as it is")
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

    @Test func aSheetThatFillsItsRoomKeepsHalfAndFull() {
        var page = SheetFit.Fitter()
        page.own(426, screen: screen)
        page.room(426, screen: screen)
        #expect(page.heights == .measuring, "a page that fills whatever room it gets (Create's sign-in) keeps half and full")
        page.own(600, screen: screen)
        #expect(page.heights == .measuring, "dragged toward full, the page grows a beat before its room is measured: it keeps half and full, never one height mid-drag (owner, Dec 16: janky, and can't go back to half)")
        page.room(600, screen: screen)
        page.own(300, screen: screen)
        #expect(page.heights == .measuring, "the keyboard shrinking the page a beat before its room keeps half and full")
        page.room(300, screen: screen)
        #expect(page.heights == .measuring, "once both are measured again it still keeps half and full")
        page.list(300, screen: screen)
        #expect(page.heights == .fits(300), "a list that reports its height later still fits the sheet to it")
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

    @Test func aSheetWaitsForItsBottomButtons() {
        var fitter = SheetFit.Fitter()
        fitter.footer(.pending, screen: screen)
        fitter.list(300, screen: screen)
        #expect(fitter.heights == .measuring, "a list whose bottom buttons are not measured yet waits instead of fitting without them")
        fitter.footer(.measured(80), screen: screen)
        #expect(fitter.heights == .fits(380), "once the bottom buttons are measured, the list and the buttons fit together in one step")
        var card = SheetFit.Fitter()
        card.footer(.pending, screen: screen)
        card.own(180, screen: screen)
        card.room(400, screen: screen)
        #expect(card.heights == .measuring, "a card waits for its bottom buttons too")
        card.footer(.measured(0), screen: screen)
        #expect(card.heights == .fits(180), "a card whose bottom row is empty fits what it shows")
        var shown = SheetFit.Fitter()
        shown.list(300, screen: screen)
        shown.footer(.pending, screen: screen)
        #expect(shown.heights == .fits(300), "a page with new bottom buttons keeps the sheet where it is until they are measured")
    }

    @Test func oneSheetHasOneBottomRow() {
        #expect(SheetFit.Footer.combined(.measured(80), .measured(60)) == .measured(80), "two bottom rows in one sheet (a pushed page and the page under it) count the taller one, never both added up")
        #expect(SheetFit.Footer.combined(.pending, .measured(60)) == .pending, "a bottom row not measured yet holds the sheet")
        #expect(SheetFit.Footer.combined(.measured(60), .pending) == .pending, "a bottom row not measured yet holds the sheet, whichever comes first")
        #expect(SheetFit.Footer.combined(.none, .measured(60)) == .measured(60), "no bottom row adds nothing")
        #expect(SheetFit.Footer.combined(.measured(60), .none) == .measured(60), "no bottom row adds nothing, whichever comes first")
        #expect(SheetFit.Footer.pending.height == 0 && SheetFit.Footer.none.height == 0, "only a measured row has a height")
        #expect(SheetFit.Footer.of(nil) == .pending, "a bottom row not measured yet holds the sheet, never counts as zero, or the sheet fits twice (review2-5)")
        #expect(SheetFit.Footer.of(60) == .measured(60), "a measured bottom row counts its height")
        var buttons = SheetFit.BottomButtons()
        #expect(buttons.footer == .pending, "a bottom row the sheet has not measured yet holds the sheet, never counts as zero (review c, tests-3)")
        buttons.measured(60)
        #expect(buttons.footer == .measured(60), "a measured bottom row counts what was measured")
        buttons.measured(0)
        #expect(buttons.footer == .measured(0), "a row measured at zero is measured, not pending")
    }

    struct ModelSheet {
        var name: String
        var rows: CGFloat?
        var shown: CGFloat = 0
        var inside: CGFloat
        var footer: CGFloat?
        func own(at height: CGFloat) -> CGFloat { rows == nil ? shown : height - inside }
    }

    enum Callback: CaseIterable { case own, room, list, footer }

    func open(_ sheet: ModelSheet, _ order: [Callback], resizeEachCallback: Bool, screen: SheetFit.Screen) -> (trail: [CGFloat], settled: Bool) {
        let bar: CGFloat = 56, bottom: CGFloat = 34
        var fitter = SheetFit.Fitter()
        if sheet.footer != nil { fitter.footer(.pending, screen: screen) }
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
                case .footer:
                    if let footer = sheet.footer { fitter.footer(.measured(footer), screen: screen) }
                }
                if resizeEachCallback, fitter.heights != was { show() }
            }
            if fitter.heights == before { return (trail, true) }
            if !resizeEachCallback { show() }
        }
        return (trail, false)
    }

    @Test func everySheetSettlesInOneStep() {
        let screen = SheetFit.Screen(full: 793, medium: 426)
        let bar: CGFloat = 56
        let sheets = [
            ModelSheet(name: "Song Info (rule around NavigationStack { List })", rows: 520, inside: 0),
            ModelSheet(name: "New Group (rule on the List inside NavigationStack)", rows: 300, inside: bar),
            ModelSheet(name: "short list", rows: 150, inside: 0),
            ModelSheet(name: "long list", rows: 1400, inside: 0),
            ModelSheet(name: "card with no list", rows: nil, shown: 260, inside: 0),
            ModelSheet(name: "reply sheet (list and a reply bar under it)", rows: 280, inside: 0, footer: 80),
            ModelSheet(name: "list just under half height", rows: 354, inside: 0),
        ]
        func orders(_ left: [Callback]) -> [[Callback]] {
            left.isEmpty ? [[]] : left.flatMap { first in orders(left.filter { $0 != first }).map { [first] + $0 } }
        }
        for sheet in sheets {
            let want = sheet.rows.map { $0 + bar + (sheet.footer ?? 0) }.map { $0 > screen.medium + 1 ? screen.medium : $0 } ?? sheet.shown
            for order in orders(Callback.allCases) {
                for each in [false, true] {
                    let run = open(sheet, order, resizeEachCallback: each, screen: screen)
                    let how = "\(sheet.name), callbacks \(order)\(each ? ", sheet resized between callbacks" : "")"
                    let trail = run.trail.prefix(12).map { String(Int($0)) }.joined(separator: " -> ")
                    #expect(run.settled, "\(how): the sheet stops resizing instead of measuring itself forever (\(trail))")
                    #expect(run.trail.allSatisfy { $0 > bar + 44 }, "\(how): never shrinks to its top bar (\(trail))")
                    #expect(abs((run.trail.last ?? 0) - want) <= 1, "\(how): opens at \(Int(want)) (\(trail))")
                    #expect(zip(run.trail, run.trail.dropFirst()).filter { abs($0.0 - $0.1) > 1 }.count <= 1, "\(how): moves once, straight to its height (\(trail))")
                }
            }
        }
    }

    @Test func aSheetOpensAtTheHeightItSettledOnBefore() {
        #expect(SheetFit.opening(remembered: nil) == .measuring, "a sheet opened for the first time measures first")
        #expect(SheetFit.opening(remembered: .fits(320)) == .fits(320), "a sheet opened again starts at the height it settled on, so it does not jump from half (owner, Dec 16)")
        #expect(SheetFit.Fitter(starting: .fits(320)).heights == .fits(320), "the fitter starts from the remembered height")
        var fitter = SheetFit.Fitter(starting: .fits(320))
        fitter.own(320, screen: screen)
        fitter.room(320, screen: screen)
        #expect(fitter.heights == .fits(320), "content as tall as its remembered sheet keeps that height")
        fitter.own(380, screen: screen)
        #expect(fitter.heights == .fits(380), "content that grew since last time still refits")
    }

    @Test func aSheetNeverSwitchesBackAndForthBetweenTwoHeights() {
        var fitter = SheetFit.Fitter()
        fitter.room(426, screen: screen)
        fitter.own(300, screen: screen)
        #expect(fitter.heights == .fits(300))
        fitter.own(360, screen: screen)
        #expect(fitter.heights == .fits(360), "content that grew moves the sheet once")
        fitter.own(300, screen: screen)
        #expect(fitter.heights == .fits(360), "going back to a height it already left is a loop: the sheet keeps the taller one (owner, Dec 16: no jitter between sizes)")
        fitter.own(420, screen: screen)
        #expect(fitter.heights == .fits(420), "real growth still moves it")
        fitter.own(250, screen: screen)
        #expect(fitter.heights == .fits(250), "a shrink to a height never shown before still fits the content")
    }
}
