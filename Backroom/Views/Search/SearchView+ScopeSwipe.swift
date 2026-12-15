import LNPopupController
import SwiftUI
import TipKit

extension SearchView {
    func press(_ action: () -> Void) {
        let touch = LastTouch.global
        guard tapGuardBox.guard.allows(touch: touch) else {
            TouchLog.log("search press ignored moved \(Int(tapGuardBox.guard.moved(of: touch)))")
            return
        }
        action()
    }

    private func swipeStartKind(at point: CGPoint) -> String {
        var view = UIApplication.shared.appKeyWindow?.hitTest(point, with: nil)
        while let current = view {
            if current is UITextField || current is UITextView { return "field" }
            if current is UIControl { return "button" }
            if current is UICollectionViewCell || current is UITableViewCell { return "row" }
            view = current.superview
        }
        return "gap"
    }

    func swipeScope(_ dx: CGFloat) {
        let start = LastTouch.global
        let first = swipeModel.kind == nil
        let kind = swipeModel.classify(startX: start.x)
        tapGuardBox.guard.note(touch: start, moved: abs(dx))
        if first {
            TouchLog.log("search swipe kind \(kind) from x \(Int(start.x))")
            TouchLog.log("search swipe start over \(swipeStartKind(at: start))")
        }
        guard kind == .tabs else {
            if first { TouchLog.log("search swipe ignored, edge swipe") }
            return
        }
        let all = SearchScope.allCases
        guard let index = all.firstIndex(of: pickedScope) else { return }
        #if DEBUG
        if first { FrameHitchMeter.shared.start(label: "search tab swipe") }
        #endif
        _ = scopeDrag.changed(dx, index: index, count: all.count)
    }

    func endScopeSwipe(_ velocity: CGFloat) {
        swipeModel.end()
        #if DEBUG
        FrameHitchMeter.shared.finish()
        #endif
        let all = SearchScope.allCases
        guard scopeDrag.dragging, let index = all.firstIndex(of: pickedScope) else { return }
        let (target, _) = scopeDrag.ended(velocity: velocity, index: index, count: all.count)
        scopeDrag.dragX = 0
        _ = scopeDrag.landed(target)
        scopeDrag.settled()
        guard target != index else { return }
        TouchLog.log("search scope swipe \(all[index].rawValue) -> \(all[target].rawValue)")
        switchScope(to: all[target])
    }

    func switchScope(to next: SearchScope) {
        let leaving = pickedScope
        pickedScope = next
        guard next != leaving else { return }
        let ticket = scopeSwitches.next()
        let finish = {
            guard scopeSwitches.holds(ticket) else { return }
            switchingScope = false
            if pickedScope != scope {
                shownPhase = .bar
                if pickedScope == .library { libraryHits = LibraryState.shared.search(query) }
                scope = pickedScope
            }
            morph(toward: glassPhase, using: SearchGlassModel.scopeGrow)
        }
        if next == scope {
            switchingScope = false
            morphing = false
            morph(toward: glassPhase, using: SearchGlassModel.scopeGrow)
            return
        }
        switchingScope = true
        if shownPhase.isResults {
            withAnimation(SearchGlassModel.scopeShrink) { shownPhase = .bar } completion: { finish() }
        } else {
            finish()
        }
    }
}
