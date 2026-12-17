import LNPopupController
import SwiftUI
import TipKit

extension SearchView {
    enum SearchPullKind { case down, edge, other }

    func pullChanged(_ value: DragGesture.Value) {
        let dx = value.translation.width
        let dy = value.translation.height
        if pullStart != value.startLocation {
            pullStart = value.startLocation
            pulling = nil
        }
        tapGuardBox.guard.note(touch: LastTouch.global, moved: hypot(dx, dy))
        if pulling == nil {
            let fromEdge = value.startLocation.x < SearchSwipeModel.edgeZone
            if fromEdge, dx > abs(dy) {
                pulling = .edge
                #if DEBUG
                FrameHitchMeter.shared.start(label: "search edge swipe")
                #endif
                edgeHeldGlass = glassInput
                keyboardUpBeforeEdge = keyboardTop.isFinite
                if keyboardUpBeforeEdge {
                    hideKeyboard()
                    #if DEBUG
                    FrameHitchMeter.shared.note("keyboard hide returned")
                    #endif
                }
            } else if dy > abs(dx), !fromEdge || dy > abs(dx) * 2, resultsAtTop {
                pulling = .down
            } else {
                pulling = .other
            }
            TouchLog.log("search pull \(pulling.map { "\($0)" } ?? "") from x \(Int(value.startLocation.x)) keyboard up=\(keyboardTop.isFinite)")
        }
        switch pulling {
        case .down: pullOffset = SearchSwipeModel.pullOffset(dragged: dy)
        case .edge:
            if close.follows { close.follow(value.translation) } else { edgeOffset = max(0, dx) }
        default: break
        }
    }

    func pullEnded(_ value: DragGesture.Value) {
        let kind = pulling
        pulling = nil
        pullStart = nil
        let spring = Animation.spring(duration: 0.35, bounce: 0.2)
        switch kind {
        case .edge:
            let closes = SearchSwipeModel.edgeCloses(pulled: value.translation.width, predicted: value.predictedEndTranslation.width)
            TouchLog.log("search edge swipe ended closes=\(closes) pulled \(Int(value.translation.width)) predicted \(Int(value.predictedEndTranslation.width)) velocity \(Int(value.velocity.width))")
            #if DEBUG
            FrameHitchMeter.shared.finish()
            #endif
            if !closes { edgeHeldGlass = nil }
            if SearchSwipeModel.keyboardAfterEdgeSwipe(wasUp: keyboardUpBeforeEdge, closed: closes) { searchFocused = true }
            if close.follows {
                if closes {
                    searchFocused = false
                    SearchSession.closedByTap = true
                    withAnimation(.easeIn(duration: 0.36)) { dissolving = true }
                }
                close.release(closes: closes)
            } else if closes {
                closeByTap()
            } else {
                withAnimation(spring) { edgeOffset = 0 }
            }
        case .down:
            let outcome = SearchSwipeModel.pullOutcome(pulled: value.translation.height)
            TouchLog.log("search pull ended \(outcome) pulled \(Int(value.translation.height))")
            switch outcome {
            case .toggleKeyboard:
                toggleKeyboard()
                withAnimation(spring) { pullOffset = 0 }
            case .stay:
                withAnimation(spring) { pullOffset = 0 }
            }
        default:
            break
        }
    }

    private func hideKeyboard() {
        searchFocused = false
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    private func toggleKeyboard() {
        if keyboardTop.isFinite {
            hideKeyboard()
        } else {
            searchFocused = true
        }
    }

    func closeByTap() {
        guard !dissolving else { return }
        searchFocused = false
        SearchSession.closedByTap = true
        withAnimation(.easeIn(duration: 0.4)) {
            dissolving = true
        } completion: {
            close()
        }
    }
}
