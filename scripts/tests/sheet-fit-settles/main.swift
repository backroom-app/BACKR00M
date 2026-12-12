import Foundation

var failed = false
func check(_ ok: Bool, _ what: String) {
    if !ok { print("FAIL", what); failed = true }
}

let full: CGFloat = 790, medium: CGFloat = 426, bar: CGFloat = 56, bottom: CGFloat = 34

struct ModelSheet {
    var name: String
    var rows: CGFloat?
    var shown: CGFloat = 0
    var inside: CGFloat
    func own(at d: CGFloat) -> CGFloat { rows == nil ? shown : d - inside }
}

enum Callback: CaseIterable { case own, room, list }

func open(_ sheet: ModelSheet, _ order: [Callback], resizeEachCallback: Bool) -> (trail: [CGFloat], settled: Bool) {
    var fitter = SheetFit.Fitter()
    var d = medium
    var trail = [d]
    func show() {
        switch fitter.heights {
        case .fits(let h): d = h
        case .grows, .measuring: d = medium
        }
        trail.append(d)
    }
    for _ in 0..<30 {
        let laidOut = d
        let before = fitter.heights
        for callback in order {
            let at = resizeEachCallback ? d : laidOut
            let was = fitter.heights
            switch callback {
            case .own: fitter.own(sheet.own(at: at), full: full)
            case .room: fitter.room(at - sheet.inside, full: full)
            case .list:
                if let rows = sheet.rows {
                    fitter.list(SheetFit.listNeed(content: CGSize(width: 390, height: rows), insetTop: bar,
                                                  container: CGSize(width: 390, height: at + bottom)), full: full)
                }
            }
            if resizeEachCallback, fitter.heights != was { show() }
        }
        if fitter.heights == before { return (trail, true) }
        if !resizeEachCallback { show() }
    }
    return (trail, false)
}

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
    let want: CGFloat? = sheet.rows.map { $0 + bar }.map { $0 > full / 2 + 1 ? medium : $0 } ?? sheet.shown
    for order in orders {
        for each in [false, true] {
            let run = open(sheet, order, resizeEachCallback: each)
            let how = "\(sheet.name), callbacks \(order)\(each ? ", sheet resized between callbacks" : "")"
            let trail = run.trail.prefix(12).map { String(Int($0)) }.joined(separator: " -> ")
            check(run.settled, "\(how): the sheet stops resizing instead of measuring itself forever (\(trail))")
            check(run.trail.allSatisfy { $0 > bar + 44 }, "\(how): never shrinks to its top bar (\(trail))")
            check(abs((run.trail.last ?? 0) - (want ?? 0)) <= 1, "\(how): opens at \(Int(want ?? 0)) (\(trail))")
        }
    }
}
exit(failed ? 1 : 0)
