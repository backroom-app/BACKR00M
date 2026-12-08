import SwiftUI
import Foundation

enum SearchGlassPhase: Equatable {
    case hidden
    case bar
    case loadingCircle
    case results(listHeight: Double, scrolls: Bool)

    var isResults: Bool {
        if case .results = self { return true }
        return false
    }
}

struct SearchGlassInput: Equatable {
    var shown = true
    var typing = false
    var loading = false
    var keyboardUp = true
    var suggestionRows = 0
    var resultRows = 0
    var barHeight = 60.0
    var resultRowHeight = 76.0
    var keyboardOverlap: Double = 0
    var availableHeight: Double = 0
}

enum SearchGlassModel {
    static let suggestionRowHeight = 52.0
    static let topMargin = 0.0
    static let smallResultRows = 5
    static let scopeShrink = Animation.spring(duration: 0.55, bounce: 0)
    static let scopeGrow = Animation.spring(duration: 0.65, bounce: 0.15)

    static func phase(for input: SearchGlassInput) -> SearchGlassPhase {
        guard input.shown else { return .hidden }
        guard input.suggestionRows + input.resultRows > 0 else {
            return input.loading && !input.typing ? .loadingCircle : .bar
        }
        let suggestions = topMargin + Double(input.suggestionRows) * suggestionRowHeight
        let content = suggestions + Double(input.resultRows) * input.resultRowHeight
        let small = suggestions + Double(min(input.resultRows, smallResultRows)) * input.resultRowHeight
        let hasMore = input.resultRows > smallResultRows
        let room = max(0, input.availableHeight - input.barHeight)
        let list = min(input.keyboardUp || !hasMore ? small : content, room)
        let visible = list - (input.keyboardUp ? input.keyboardOverlap : 0)
        return .results(listHeight: list, scrolls: content > visible + 0.5)
    }

    static func nextStep(from shown: SearchGlassPhase, toward target: SearchGlassPhase, newQuery: Bool) -> SearchGlassPhase {
        if shown == .bar, target.isResults, newQuery { return .loadingCircle }
        return target
    }
}
